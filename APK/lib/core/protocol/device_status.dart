/// Parsed reply to `STATUS`.
///
/// Firmware 0.1.0 format:
/// ```
/// OK STATUS
/// FW 0.1.0
/// STATE IDLE  ANGLE 90
/// REST 90  A 45  B 135
/// HOLD 400  SPEED 4  PAUSE 500
/// VERIFY 0  BUTTON 1  TIMEOUT 120
/// QUEUE A 0 B 0
/// REMIND A 0 B 0
/// SENSOR EMPTY
/// BATTERY 7400 mV
/// SETTINGS SAVED
/// ```
class DeviceStatus {
  const DeviceStatus({
    this.firmware,
    this.state,
    this.angle,
    this.rest,
    this.angleA,
    this.angleB,
    this.holdMs,
    this.speed,
    this.pauseMs,
    this.verify,
    this.buttonMode,
    this.timeoutS,
    this.queueA = 0,
    this.queueB = 0,
    this.remindA = 0,
    this.remindB = 0,
    this.sensorPill,
    this.batteryMv,
    this.settingsSaved,
  });

  final String? firmware;
  final String? state;
  final int? angle;
  final int? rest;
  final int? angleA;
  final int? angleB;
  final int? holdMs;
  final int? speed;
  final int? pauseMs;
  final bool? verify;
  final bool? buttonMode;
  final int? timeoutS;
  final int queueA;
  final int queueB;
  final int remindA;
  final int remindB;
  final bool? sensorPill;
  final int? batteryMv;
  final bool? settingsSaved;

  static DeviceStatus parse(List<String> lines) {
    final kv = <String, String>{};
    for (final raw in lines) {
      final t = raw.trim().split(RegExp(r'\s+'));
      if (t.isEmpty) continue;
      final head = t[0].toUpperCase();
      if (head == 'OK') continue;
      if (head == 'QUEUE' || head == 'REMIND') {
        // QUEUE A 0 B 0
        for (var i = 1; i + 1 < t.length; i += 2) {
          kv['$head.${t[i].toUpperCase()}'] = t[i + 1];
        }
      } else {
        // KEY value  KEY value ...
        for (var i = 0; i + 1 < t.length; i += 2) {
          kv[t[i].toUpperCase()] = t[i + 1];
        }
      }
    }
    int? i(String k) => kv[k] == null ? null : int.tryParse(kv[k]!);
    bool? b(String k) => kv[k] == null ? null : kv[k] == '1';
    return DeviceStatus(
      firmware: kv['FW'],
      state: kv['STATE'],
      angle: i('ANGLE'),
      rest: i('REST'),
      angleA: i('A'),
      angleB: i('B'),
      holdMs: i('HOLD'),
      speed: i('SPEED'),
      pauseMs: i('PAUSE'),
      verify: b('VERIFY'),
      buttonMode: b('BUTTON'),
      timeoutS: i('TIMEOUT'),
      queueA: i('QUEUE.A') ?? 0,
      queueB: i('QUEUE.B') ?? 0,
      remindA: i('REMIND.A') ?? 0,
      remindB: i('REMIND.B') ?? 0,
      sensorPill: kv['SENSOR'] == null ? null : kv['SENSOR']!.toUpperCase() == 'PILL',
      batteryMv: i('BATTERY'),
      settingsSaved: kv['SETTINGS'] == null ? null : kv['SETTINGS']!.toUpperCase() == 'SAVED',
    );
  }
}
