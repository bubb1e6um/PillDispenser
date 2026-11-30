import 'dart:async';

import 'package:flutter_bluetooth_classic_serial/flutter_bluetooth_classic.dart';

import 'device_transport.dart';

/// Bluetooth Classic SPP (HC-05 / HC-06).
class ClassicTransport implements DeviceTransport {
  ClassicTransport(this.address);

  final String address;
  final _bt = FlutterBluetoothClassic();
  final _incoming = StreamController<List<int>>.broadcast();
  final _disconnected = StreamController<void>.broadcast();
  final _subs = <StreamSubscription<dynamic>>[];
  bool _connected = false;

  @override
  Stream<List<int>> get incoming => _incoming.stream;

  @override
  Stream<void> get disconnected => _disconnected.stream;

  /// RFCOMM connect can take a while when the module is slow to answer.
  static const connectTimeout = Duration(seconds: 20);

  @override
  Future<void> connect() async {
    // The plugin's connect() returns true as soon as the attempt *starts*;
    // the real outcome arrives later on the connection stream.
    final outcome = Completer<bool>();
    _subs
      ..add(_bt.onDataReceived.listen((d) {
        if (d.deviceAddress.isEmpty || d.deviceAddress == address) _incoming.add(d.data);
      }))
      ..add(_bt.onConnectionChanged.listen((s) {
        if (s.deviceAddress.isNotEmpty && s.deviceAddress != address) return;
        if (!outcome.isCompleted) {
          outcome.complete(s.isConnected);
        } else if (_connected && !s.isConnected) {
          _connected = false;
          _disconnected.add(null);
        }
      }));
    try {
      final started = await _bt.connect(address);
      final ok = started && await outcome.future.timeout(connectTimeout, onTimeout: () => false);
      if (!ok) throw StateError('Could not open RFCOMM socket to $address');
    } catch (_) {
      await _cancelSubs();
      try {
        await _bt.disconnect();
      } catch (_) {}
      rethrow;
    }
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    try {
      await _bt.disconnect();
    } finally {
      await _cancelSubs();
    }
  }

  @override
  Future<void> write(List<int> bytes) async {
    final ok = await _bt.sendData(bytes);
    if (!ok) throw StateError('Write failed');
  }

  Future<void> _cancelSubs() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
  }

  /// Devices paired in Android Bluetooth settings.
  static Future<List<SavedDevice>> pairedDevices() async {
    final bt = FlutterBluetoothClassic();
    final list = await bt.getPairedDevices();
    return [
      for (final d in list)
        SavedDevice(address: d.address, name: d.name, kind: TransportKind.classic),
    ];
  }
}
