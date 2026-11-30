import 'package:flutter/services.dart';

/// Bridge to the Android side of background reminders
/// (see `android/.../BackgroundChannel.kt`).
class Background {
  Background._();
  static final instance = Background._();

  static const _channel = MethodChannel('kg.team2.pill_dispenser/background');

  /// Called when the exact alarm for the next dose fires.
  void onAlarm(Future<void> Function() handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onAlarm') await handler();
    });
  }

  Future<void> scheduleAlarm(DateTime at) =>
      _invoke('scheduleAlarm', {'atMillis': at.millisecondsSinceEpoch});

  Future<void> cancelAlarm() => _invoke('cancelAlarm');

  /// Foreground service with an ongoing notification; keeps the Bluetooth
  /// link and the reminder loop alive when the app is closed.
  Future<void> startService(String title, String text) =>
      _invoke('startService', {'title': title, 'text': text});

  Future<void> stopService() => _invoke('stopService');

  Future<bool> isIgnoringBatteryOptimizations() async =>
      await _invoke<bool>('isIgnoringBatteryOptimizations') ?? true;

  Future<void> requestIgnoreBatteryOptimizations() => _invoke('requestIgnoreBatteryOptimizations');

  Future<bool> canScheduleExactAlarms() async => await _invoke<bool>('canScheduleExactAlarms') ?? true;

  /// Missing on platforms without the native side (tests, desktop): no-op.
  Future<T?> _invoke<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    }
  }
}
