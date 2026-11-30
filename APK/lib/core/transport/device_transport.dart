/// Kind of Bluetooth module on the dispenser.
enum TransportKind {
  /// HC-05 / HC-06: paired in Android settings, RFCOMM socket.
  classic,

  /// HM-10 / JDY / AT-09: BLE UART service.
  ble;

  static TransportKind fromName(String? s) =>
      TransportKind.values.firstWhere((k) => k.name == s, orElse: () => TransportKind.classic);
}

/// A device the user picked and the app remembers.
class SavedDevice {
  const SavedDevice({required this.address, required this.name, required this.kind});

  final String address;
  final String name;
  final TransportKind kind;
}

/// Byte pipe to the dispenser. The firmware treats the module as a plain
/// serial port, so both implementations only move bytes.
abstract class DeviceTransport {
  /// Raw bytes from the device.
  Stream<List<int>> get incoming;

  /// Emits once when the link drops after a successful [connect].
  Stream<void> get disconnected;

  Future<void> connect();

  Future<void> disconnect();

  Future<void> write(List<int> bytes);
}
