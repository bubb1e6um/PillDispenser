import 'package:flutter_test/flutter_test.dart';
import 'package:pill_dispenser/core/db/database.dart';
import 'package:pill_dispenser/features/history/history_screen.dart';
import 'package:pill_dispenser/features/schedule/reminder_service.dart';

Schedule sched({int minute = 9 * 60, int weekdays = 0x7F}) =>
    Schedule(id: 1, slot: 'A', minuteOfDay: minute, weekdays: weekdays, count: 1, enabled: true);

DoseLog log(String status, {int? scheduleId = 1}) =>
    DoseLog(id: 0, slot: 'A', at: DateTime(2026), status: status, count: 1, scheduleId: scheduleId);

void main() {
  // 2026-11-30 is a Monday.
  final monday9 = DateTime(2026, 11, 30, 9, 0);

  test('due exactly at time and within grace', () {
    expect(ReminderService.dueTime(sched(), monday9), DateTime(2026, 11, 30, 9));
    expect(ReminderService.dueTime(sched(), monday9.add(const Duration(minutes: 4))), isNotNull);
  });

  test('not due before time or after grace', () {
    expect(ReminderService.dueTime(sched(), monday9.subtract(const Duration(minutes: 1))), isNull);
    expect(ReminderService.dueTime(sched(), monday9.add(const Duration(minutes: 6))), isNull);
  });

  test('weekday mask: bit 0 is Monday', () {
    expect(ReminderService.dueTime(sched(weekdays: 0x01), monday9), isNotNull);
    expect(ReminderService.dueTime(sched(weekdays: 0x40), monday9), isNull); // Sunday only
  });

  test('adherence ignores manual and pending', () {
    expect(adherence([log('taken'), log('missed'), log('pending'), log('manual', scheduleId: null)]), 0.5);
    expect(adherence([log('manual', scheduleId: null)]), isNull);
  });

  test('nextDue picks the earliest upcoming time', () {
    final s1 = sched(minute: 9 * 60);
    final s2 = Schedule(id: 2, slot: 'B', minuteOfDay: 8 * 60, weekdays: 0x7F, count: 1, enabled: true);
    // Monday 08:30 -> today 09:00
    expect(ReminderService.nextDue([s1, s2], DateTime(2026, 11, 30, 8, 30)), DateTime(2026, 11, 30, 9));
    // Monday 09:00 exactly -> not "after now", so tomorrow 08:00
    expect(ReminderService.nextDue([s1, s2], monday9), DateTime(2026, 12, 1, 8));
  });

  test('nextDue respects weekdays and disabled schedules', () {
    final sundayOnly = sched(weekdays: 0x40);
    expect(ReminderService.nextDue([sundayOnly], monday9), DateTime(2026, 12, 6, 9));
    final off = Schedule(id: 3, slot: 'A', minuteOfDay: 600, weekdays: 0x7F, count: 1, enabled: false);
    expect(ReminderService.nextDue([off], monday9), isNull);
    expect(ReminderService.nextDue([sched(weekdays: 0)], monday9), isNull);
  });
}
