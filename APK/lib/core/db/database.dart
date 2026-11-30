import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// What is loaded in compartment A or B. Exactly one row per slot.
class Medications extends Table {
  TextColumn get slot => text()(); // 'A' | 'B'
  TextColumn get name => text().withDefault(const Constant(''))();
  TextColumn get dosage => text().withDefault(const Constant(''))();
  IntColumn get color => integer().withDefault(const Constant(0xFF3D7BFF))();
  IntColumn get pillsLeft => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {slot};
}

/// A daily reminder: time of day, weekdays, pill count.
class Schedules extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slot => text()();
  IntColumn get minuteOfDay => integer()(); // 0..1439
  /// Bit 0 = Monday ... bit 6 = Sunday.
  IntColumn get weekdays => integer().withDefault(const Constant(0x7F))();
  IntColumn get count => integer().withDefault(const Constant(1))();
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
}

/// Dose outcome. [status]: taken | missed | error | manual | offline.
class DoseLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get slot => text()();
  DateTimeColumn get at => dateTime()();
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  IntColumn get scheduleId => integer().nullable()();
  TextColumn get status => text()();
  IntColumn get count => integer().withDefault(const Constant(1))();
}

@DriftDatabase(tables: [Medications, Schedules, DoseLogs])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? driftDatabase(name: 'pill_dispenser'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await batch((b) {
        b.insertAll(medications, [
          MedicationsCompanion.insert(slot: 'A'),
          MedicationsCompanion.insert(slot: 'B', color: const Value(0xFF8B5CF6)),
        ]);
      });
    },
  );

  // Medications
  Stream<List<Medication>> watchMedications() =>
      (select(medications)..orderBy([(t) => OrderingTerm(expression: t.slot)])).watch();

  Future<void> saveMedication(MedicationsCompanion m) => into(medications).insertOnConflictUpdate(m);

  Future<void> adjustPills(String slot, int delta) => customUpdate(
    'UPDATE medications SET pills_left = MAX(0, pills_left + ?) WHERE slot = ?',
    variables: [Variable.withInt(delta), Variable.withString(slot)],
    updates: {medications},
  );

  // Schedules
  Stream<List<Schedule>> watchSchedules() =>
      (select(schedules)..orderBy([(t) => OrderingTerm(expression: t.minuteOfDay)])).watch();

  Future<List<Schedule>> activeSchedules() =>
      (select(schedules)..where((t) => t.enabled.equals(true))).get();

  Future<int> saveSchedule(SchedulesCompanion s) => into(schedules).insertOnConflictUpdate(s);

  Future<void> deleteSchedule(int id) => (delete(schedules)..where((t) => t.id.equals(id))).go();

  // Log
  Stream<List<DoseLog>> watchLog({DateTime? since}) {
    final q = select(doseLogs)..orderBy([(t) => OrderingTerm.desc(t.at)]);
    if (since != null) q.where((t) => t.at.isBiggerOrEqualValue(since));
    return q.watch();
  }

  Future<int> addLog(DoseLogsCompanion e) => into(doseLogs).insert(e);

  Future<void> setLogStatus(int id, String status) =>
      (update(doseLogs)..where((t) => t.id.equals(id))).write(DoseLogsCompanion(status: Value(status)));

  /// Whether a reminder for this schedule already fired at [scheduledAt].
  Future<bool> hasLogFor(int scheduleId, DateTime scheduledAt) async {
    final r = await (select(doseLogs)
          ..where((t) => t.scheduleId.equals(scheduleId) & t.scheduledAt.equals(scheduledAt))
          ..limit(1))
        .get();
    return r.isNotEmpty;
  }
}
