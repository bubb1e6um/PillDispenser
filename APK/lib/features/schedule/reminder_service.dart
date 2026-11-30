import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../core/db/database.dart';
import '../../core/notifications.dart';
import '../../core/protocol/device_event.dart';
import '../../core/providers.dart';
import '../../l10n/app_localizations.dart';
import '../device/device_controller.dart';

/// Dose log statuses.
class DoseStatus {
  static const pending = 'pending';
  static const taken = 'taken';
  static const missed = 'missed';
  static const error = 'error';
  static const manual = 'manual';
  static const offline = 'offline';
}

final reminderServiceProvider = Provider<ReminderService>((ref) {
  final s = ReminderService(ref);
  ref.onDispose(s.dispose);
  s.start();
  return s;
});

/// Firmware 0.1 has no clock, so the phone owns the schedule: at the right
/// time it sends `REMIND`, then turns device events into dose log entries.
///
/// Runs while the app process is alive. A foreground service for the
/// background case is the next step (see APP.md).
class ReminderService {
  ReminderService(this.ref);

  final Ref ref;
  Timer? _timer;
  StreamSubscription<DeviceEvent>? _sub;

  /// Open reminder per slot -> dose log id.
  final _pending = <Slot, int>{};

  /// A reminder is still sent if the app wakes up this late.
  static const grace = Duration(minutes: 5);

  AppDatabase get _db => ref.read(databaseProvider);
  AppLocalizations get _l => lookupAppLocalizations(const Locale('en'));

  void start() {
    _sub = ref.read(deviceProvider.notifier).events.listen(_onEvent);
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => tick());
    Future.microtask(tick);
  }

  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
  }

  /// Fires reminders that are due. Public for tests.
  Future<void> tick([DateTime? nowOverride]) async {
    final now = nowOverride ?? DateTime.now();
    for (final s in await _db.activeSchedules()) {
      final due = dueTime(s, now);
      if (due == null) continue;
      if (await _db.hasLogFor(s.id, due)) continue;
      await _fire(s, due);
    }
  }

  /// Today's occurrence of [s] if it is due now (within [grace]).
  static DateTime? dueTime(Schedule s, DateTime now) {
    if ((s.weekdays >> (now.weekday - 1)) & 1 == 0) return null;
    final at = DateTime(now.year, now.month, now.day, s.minuteOfDay ~/ 60, s.minuteOfDay % 60);
    final late = now.difference(at);
    if (late.isNegative || late > grace) return null;
    return at;
  }

  Future<void> _fire(Schedule s, DateTime due) async {
    final slot = Slot.parse(s.slot)!;
    final med = (await _db.watchMedications().first).where((m) => m.slot == s.slot).firstOrNull;
    final name = (med == null || med.name.isEmpty) ? _l.compartment(s.slot) : med.name;
    final device = ref.read(deviceProvider.notifier);
    var sent = false;
    if (ref.read(deviceProvider).connected) {
      try {
        sent = (await device.send('REMIND ${s.slot} ${s.count}')).ok;
      } catch (_) {}
    }
    final id = await _db.addLog(DoseLogsCompanion.insert(
      slot: s.slot,
      at: DateTime.now(),
      scheduledAt: Value(due),
      scheduleId: Value(s.id),
      status: sent ? DoseStatus.pending : DoseStatus.offline,
      count: Value(s.count),
    ));
    if (sent) {
      _pending[slot] = id;
      await _notify(s.id, _l.notifyTimeTitle, _l.notifyTimeBody(s.count, name));
    } else {
      await _notify(s.id, _l.notifyOfflineTitle, _l.notifyOfflineBody(name));
    }
  }

  Future<void> _onEvent(DeviceEvent e) async {
    switch (e) {
      case DispensedEvent(:final slot):
        await _db.adjustPills(slot.code, -1);
        final id = _pending[slot];
        if (id != null) {
          await _db.setLogStatus(id, DoseStatus.taken);
          // Further DISPENSED events of the same reminder only count pills.
          _pending.remove(slot);
          _takenRecently[slot] = DateTime.now();
        } else if (!_isTail(slot)) {
          await _db.addLog(DoseLogsCompanion.insert(slot: slot.code, at: DateTime.now(), status: DoseStatus.manual));
        }
      case MissedEvent(:final slot):
        final id = _pending.remove(slot);
        if (id != null) await _db.setLogStatus(id, DoseStatus.missed);
        await _notify(900 + slot.index, _l.notifyMissedTitle, _l.notifyMissedBody(slot.code));
      case ErrorEvent(:final code, :final slot):
        if (slot != null) {
          final id = _pending.remove(slot);
          if (id != null) {
            await _db.setLogStatus(id, DoseStatus.error);
          } else {
            await _db.addLog(DoseLogsCompanion.insert(slot: slot.code, at: DateTime.now(), status: DoseStatus.error));
          }
        }
        await _notify(950, _l.notifyErrorTitle, _l.notifyErrorBody(code, slot?.code ?? '-'));
      default:
        break;
    }
  }

  /// After a multi-pill reminder resolves, the remaining DISPENSED events
  /// arrive within a few seconds; they belong to the same dose.
  final _takenRecently = <Slot, DateTime>{};
  bool _isTail(Slot slot) {
    final t = _takenRecently[slot];
    return t != null && DateTime.now().difference(t) < const Duration(seconds: 30);
  }

  Future<void> _notify(int id, String title, String body) async {
    if (ref.read(prefsProvider).getBool(PrefKeys.notifications) == false) return;
    await Notifications.instance.show(id, title, body);
  }
}
