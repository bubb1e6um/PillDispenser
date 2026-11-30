import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'db/database.dart';

/// Overridden in `main()` once SharedPreferences is loaded.
final prefsProvider = Provider<SharedPreferences>((ref) => throw UnimplementedError());

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final medicationsProvider = StreamProvider<List<Medication>>(
  (ref) => ref.watch(databaseProvider).watchMedications(),
);

final schedulesProvider = StreamProvider<List<Schedule>>(
  (ref) => ref.watch(databaseProvider).watchSchedules(),
);

final logProvider = StreamProvider<List<DoseLog>>(
  (ref) => ref.watch(databaseProvider).watchLog(since: DateTime.now().subtract(const Duration(days: 31))),
);

/// Ticks every minute so time-dependent screens (today's doses) refresh.
final minuteTickProvider = StreamProvider.autoDispose<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 30), (_) => DateTime.now());
});

class PrefKeys {
  static const onboardingDone = 'onboarding_done';
  static const deviceAddress = 'device_address';
  static const deviceName = 'device_name';
  static const deviceKind = 'device_kind';
  static const notifications = 'notifications';
  static const bleService = 'ble_service';
  static const bleChar = 'ble_char';
}
