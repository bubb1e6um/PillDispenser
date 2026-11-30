/// Pill compartment on the dispenser.
enum Slot {
  a('A'),
  b('B');

  const Slot(this.code);
  final String code;

  static Slot? parse(String s) => switch (s.toUpperCase()) {
    'A' || '1' => Slot.a,
    'B' || '2' => Slot.b,
    _ => null,
  };
}

/// Unsolicited `EVT ...` line from the firmware.
sealed class DeviceEvent {
  const DeviceEvent();

  static DeviceEvent parse(String line) {
    final t = line.trim().split(RegExp(r'\s+'));
    // t[0] == 'EVT'
    final kind = t.length > 1 ? t[1].toUpperCase() : '';
    Slot? slotAt(int i) => t.length > i ? Slot.parse(t[i]) : null;
    switch (kind) {
      case 'READY':
        return ReadyEvent(
          version: t.length > 2 ? t[2] : '',
          settingsLoaded: t.length > 3 && t[3].toUpperCase() == 'SETTINGS_LOADED',
        );
      case 'DISPENSED':
        final s = slotAt(2);
        if (s != null) return DispensedEvent(s);
      case 'MISSED':
        final s = slotAt(2);
        if (s != null) return MissedEvent(s);
      case 'REMIND':
        final s = slotAt(2);
        if (s != null) {
          return RemindEvent(s, t.length > 3 ? int.tryParse(t[3]) ?? 1 : 1);
        }
      case 'BUTTON':
        return ButtonEvent(longPress: t.length > 2 && t[2].toUpperCase() == 'LONG');
      case 'ERROR':
        final code = t.length > 2 ? t[2].toUpperCase() : '';
        return ErrorEvent(code, slotAt(3));
    }
    return UnknownEvent(line);
  }
}

class ReadyEvent extends DeviceEvent {
  const ReadyEvent({required this.version, required this.settingsLoaded});
  final String version;
  final bool settingsLoaded;
}

class DispensedEvent extends DeviceEvent {
  const DispensedEvent(this.slot);
  final Slot slot;
}

class MissedEvent extends DeviceEvent {
  const MissedEvent(this.slot);
  final Slot slot;
}

class RemindEvent extends DeviceEvent {
  const RemindEvent(this.slot, this.count);
  final Slot slot;
  final int count;
}

class ButtonEvent extends DeviceEvent {
  const ButtonEvent({required this.longPress});
  final bool longPress;
}

class ErrorEvent extends DeviceEvent {
  const ErrorEvent(this.code, this.slot);
  final String code; // e.g. NOPILL
  final Slot? slot;
}

class UnknownEvent extends DeviceEvent {
  const UnknownEvent(this.raw);
  final String raw;
}
