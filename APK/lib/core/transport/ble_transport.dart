import 'dart:async';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'device_transport.dart';

/// BLE UART (HM-10 / JDY / AT-09). Most such modules expose service FFE0
/// with a single characteristic FFE1 for both notify and write.
class BleTransport implements DeviceTransport {
  BleTransport(
    this.address, {
    this.serviceUuid = 'FFE0',
    this.characteristicUuid = 'FFE1',
  });

  final String address;
  final String serviceUuid;
  final String characteristicUuid;

  /// Classic BLE 4.0 payload limit; HM-10 does not negotiate a larger MTU.
  static const chunkSize = 20;

  final _incoming = StreamController<List<int>>.broadcast();
  final _disconnected = StreamController<void>.broadcast();
  final _subs = <StreamSubscription<dynamic>>[];
  BluetoothDevice? _device;
  BluetoothCharacteristic? _char;
  bool _connected = false;

  @override
  Stream<List<int>> get incoming => _incoming.stream;

  @override
  Stream<void> get disconnected => _disconnected.stream;

  @override
  Future<void> connect() async {
    final device = BluetoothDevice.fromId(address);
    _device = device;
    await device.connect(license: License.nonprofit, timeout: const Duration(seconds: 15), mtu: null);
    final services = await device.discoverServices();
    final svc = services.where((s) => s.uuid == Guid(serviceUuid)).firstOrNull;
    final ch = svc?.characteristics.where((c) => c.uuid == Guid(characteristicUuid)).firstOrNull;
    if (ch == null) {
      await device.disconnect();
      throw StateError('Service $serviceUuid / characteristic $characteristicUuid not found');
    }
    _char = ch;
    _subs
      ..add(ch.onValueReceived.listen(_incoming.add))
      ..add(device.connectionState.listen((s) {
        if (_connected && s == BluetoothConnectionState.disconnected) {
          _connected = false;
          _disconnected.add(null);
        }
      }));
    await ch.setNotifyValue(true);
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    await _device?.disconnect();
  }

  @override
  Future<void> write(List<int> bytes) async {
    final ch = _char;
    if (ch == null) throw StateError('Not connected');
    final noResp = ch.properties.writeWithoutResponse;
    for (var i = 0; i < bytes.length; i += chunkSize) {
      final end = i + chunkSize < bytes.length ? i + chunkSize : bytes.length;
      await ch.write(bytes.sublist(i, end), withoutResponse: noResp);
    }
  }
}
