import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/protocol/device_event.dart';
import '../../core/protocol/device_protocol.dart';
import '../../core/protocol/device_status.dart';
import '../../core/providers.dart';
import '../../core/transport/ble_transport.dart';
import '../../core/transport/classic_transport.dart';
import '../../core/transport/device_transport.dart';

enum ConnStatus { disconnected, connecting, connected }

class DeviceState {
  const DeviceState({this.status = ConnStatus.disconnected, this.device, this.info, this.error});

  final ConnStatus status;
  final SavedDevice? device;
  final DeviceStatus? info;
  final String? error;

  bool get connected => status == ConnStatus.connected;

  DeviceState copyWith({ConnStatus? status, SavedDevice? device, DeviceStatus? info, String? error, bool clearError = false}) =>
      DeviceState(
        status: status ?? this.status,
        device: device ?? this.device,
        info: info ?? this.info,
        error: clearError ? null : (error ?? this.error),
      );
}

class NotConnected implements Exception {
  const NotConnected();
  @override
  String toString() => 'Dispenser is not connected';
}

final deviceProvider = NotifierProvider<DeviceController, DeviceState>(DeviceController.new);

/// Console lines, newest last, capped.
final consoleProvider = NotifierProvider<ConsoleLog, List<LogLine>>(ConsoleLog.new);

class ConsoleLog extends Notifier<List<LogLine>> {
  static const cap = 500;

  @override
  List<LogLine> build() => const [];

  void add(LogLine l) {
    final next = [...state, l];
    state = next.length > cap ? next.sublist(next.length - cap) : next;
  }

  void clear() => state = const [];
}

class DeviceController extends Notifier<DeviceState> {
  DeviceTransport? _transport;
  DeviceProtocol? _protocol;
  final _subs = <StreamSubscription<dynamic>>[];
  final _events = StreamController<DeviceEvent>.broadcast();
  Timer? _reconnect;
  bool _userDisconnected = false;
  int _retries = 0;

  /// Device events for other services (reminders, history).
  Stream<DeviceEvent> get events => _events.stream;

  @override
  DeviceState build() {
    ref.onDispose(() {
      _reconnect?.cancel();
      _teardown();
      _events.close();
    });
    final saved = _loadSaved();
    if (saved != null) {
      // Auto-connect on start; failure just leaves us disconnected.
      Future.microtask(() => connect(saved));
    }
    return DeviceState(device: saved);
  }

  SavedDevice? _loadSaved() {
    final p = ref.read(prefsProvider);
    final addr = p.getString(PrefKeys.deviceAddress);
    if (addr == null) return null;
    return SavedDevice(
      address: addr,
      name: p.getString(PrefKeys.deviceName) ?? addr,
      kind: TransportKind.fromName(p.getString(PrefKeys.deviceKind)),
    );
  }

  Future<void> _save(SavedDevice d) async {
    final p = ref.read(prefsProvider);
    await p.setString(PrefKeys.deviceAddress, d.address);
    await p.setString(PrefKeys.deviceName, d.name);
    await p.setString(PrefKeys.deviceKind, d.kind.name);
  }

  Future<void> forget() async {
    await disconnect();
    final p = ref.read(prefsProvider);
    await p.remove(PrefKeys.deviceAddress);
    await p.remove(PrefKeys.deviceName);
    await p.remove(PrefKeys.deviceKind);
    state = const DeviceState();
  }

  Future<bool> connect(SavedDevice d) async {
    if (state.status == ConnStatus.connecting) return false;
    _reconnect?.cancel();
    _userDisconnected = false;
    await _teardown();
    state = DeviceState(status: ConnStatus.connecting, device: d);
    final p = ref.read(prefsProvider);
    final t = switch (d.kind) {
      TransportKind.classic => ClassicTransport(d.address),
      TransportKind.ble => BleTransport(
        d.address,
        serviceUuid: p.getString(PrefKeys.bleService) ?? 'FFE0',
        characteristicUuid: p.getString(PrefKeys.bleChar) ?? 'FFE1',
      ),
    };
    try {
      await t.connect();
    } catch (e) {
      // Only keep retrying the dispenser we already know. A failed first
      // attempt with a new device falls back to the saved one.
      final saved = _loadSaved();
      state = DeviceState(device: saved, error: e.toString());
      if (saved?.address == d.address) _scheduleReconnect();
      return false;
    }
    _transport = t;
    final proto = DeviceProtocol(t);
    _protocol = proto;
    _subs
      ..add(proto.events.listen(_onEvent))
      ..add(proto.log.listen(ref.read(consoleProvider.notifier).add))
      ..add(t.disconnected.listen((_) => _onLinkLost()));
    state = DeviceState(status: ConnStatus.connected, device: d);
    _retries = 0;
    await _save(d);
    // Some HC-05 boards reset the Arduino on connect; give it a moment.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    unawaited(refreshStatus());
    return true;
  }

  Future<void> disconnect() async {
    _userDisconnected = true;
    _reconnect?.cancel();
    await _teardown();
    state = DeviceState(device: state.device);
  }

  Future<void> _teardown() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    final proto = _protocol;
    final t = _transport;
    _protocol = null;
    _transport = null;
    await proto?.dispose();
    try {
      await t?.disconnect();
    } catch (_) {}
  }

  void _onLinkLost() {
    _teardown();
    state = DeviceState(device: state.device, error: 'Connection lost');
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_userDisconnected) return;
    final d = state.device;
    if (d == null) return;
    _reconnect?.cancel();
    // Back off: 10 s, 20 s, 40 s ... up to 5 min, to spare the battery
    // while the dispenser is off.
    final delay = Duration(seconds: (10 << _retries.clamp(0, 5)).clamp(10, 300));
    _retries++;
    _reconnect = Timer(delay, () {
      if (!state.connected && !_userDisconnected) connect(d);
    });
  }

  void _onEvent(DeviceEvent e) {
    if (e is ReadyEvent) {
      // Device rebooted: settings may have changed, re-read.
      unawaited(refreshStatus());
    }
    _events.add(e);
  }

  /// Sends a raw command. Throws [NotConnected], [CommandTimeout].
  Future<CommandReply> send(String command) {
    final p = _protocol;
    if (p == null) return Future.error(const NotConnected());
    return p.send(command);
  }

  Future<DeviceStatus?> refreshStatus() async {
    try {
      final r = await send('STATUS');
      if (!r.ok) return null;
      final s = DeviceStatus.parse(r.lines);
      state = state.copyWith(info: s, clearError: true);
      return s;
    } catch (_) {
      return null;
    }
  }
}
