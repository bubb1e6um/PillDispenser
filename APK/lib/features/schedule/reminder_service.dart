import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../../core/background.dart';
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
/// In the background it is woken by an exact Android alarm at the next dose
/// time, and a foreground service keeps the process (and the Bluetooth link)
/// alive while a dispenser and enabled reminders exist.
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

  /// How long to wait for the dispenser to (re)connect before a due
  /// reminder is logged as offline.
  static const connectWait = Duration(seconds: 25);

  Future<void>? _ticking;
  ProviderSubscription<dynamic>? _schedSub;
  ProviderSubscription<dynamic>? _devSub;

  void start() {
    _sub = ref.read(deviceProvider.notifier).events.listen(_onEvent);
    _timer = Timer.periodic(const Duration(seconds: 15), (_) => tick());
    Background.instance.onAlarm(() => tick());
    // Re-plan the alarm and the background service whenever the schedule
    // or the saved dispenser changes.
    _schedSub = ref.listen(schedulesProvider, (_, _) => replan());
    _devSub = ref.listen(deviceProvider.select((d) => d.device?.address), (_, _) => replan());
    Future.microtask(() async {
      await tick();
      await replan();
    });
  }

  void dispose() {
    _timer?.cancel();
    _sub?.cancel();
    _schedSub?.close();
    _devSub?.close();
  }

  /// Fires reminders that are due. Overlapping calls (timer + alarm) share
  /// one run so a dose is never sent twice.
  Future<void> tick([DateTime? nowOverride]) => _ticking ??= _tick(nowOverride).whenComplete(() => _ticking = null);

  Future<void> _tick(DateTime? nowOverride) async {
    final now = nowOverride ?? DateTime.now();
    var fired = false;
    for (final s in await _db.activeSchedules()) {
      final due = dueTime(s, now);
      if (due == null) continue;
      if (await _db.hasLogFor(s.id, due)) continue;
      await _fire(s, due);
      fired = true;
    }
    if (fired) await replan();
  }

  /// Next moment any enabled schedule is due after [now], within a week.
  static DateTime? nextDue(Iterable<Schedule> schedules, DateTime now) {
    DateTime? best;
    for (final s in schedules.where((s) => s.enabled && s.weekdays & 0x7F != 0)) {
      for (var d = 0; d <= 7; d++) {
        final day = DateTime(now.year, now.month, now.day + d);
        if ((s.weekdays >> (day.weekday - 1)) & 1 == 0) continue;
        final at = DateTime(day.year, day.month, day.day, s.minuteOfDay ~/ 60, s.minuteOfDay % 60);
        if (!at.isAfter(now)) continue;
        if (best == null || at.isBefore(best)) best = at;
        break;
      }
    }
    return best;
  }

  /// Schedules the wake-up alarm for the next dose and starts or stops the
  /// foreground service.
  Future<void> replan() async {
    final schedules = await _db.activeSchedules();
    final next = nextDue(schedules, DateTime.now());
    final bg = Background.instance;
    if (next == null) {
      await bg.cancelAlarm();
    } else {
      await bg.scheduleAlarm(next);
    }
    final hasDevice = ref.read(deviceProvider).device != null;
    if (next == null || !hasDevice) {
      await bg.stopService();
      return;
    }
    final s = schedules.firstWhere((s) => nextDue([s], DateTime.now()) == next);
    final med = (await _db.watchMedications().first).where((m) => m.slot == s.slot).firstOrNull;
    final name = (med == null || med.name.isEmpty) ? _l.compartment(s.slot) : med.name;
    final now = DateTime.now();
    final sameDay = next.year == now.year && next.month == now.month && next.day == now.day;
    final hh = next.hour.toString().padLeft(2, '0');
    final mm = next.minute.toString().padLeft(2, '0');
    await bg.startService(
      _l.bgTitle,
      sameDay ? _l.bgNextToday(name, '$hh:$mm') : _l.bgNextLater(name, '$hh:$mm', DateFormat.EEEE().format(next)),
    );
  }

  /// Waits for the saved dispenser to connect (starting a connect if idle).
  Future<bool> _ensureConnected() async {
    final device = ref.read(deviceProvider.notifier);
    var st = ref.read(deviceProvider);
    if (st.connected) return true;
    final saved = st.device;
    if (saved == null) return false;
    if (st.status == ConnStatus.disconnected) unawaited(device.connect(saved));
    final deadline = DateTime.now().add(connectWait);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      st = ref.read(deviceProvider);
      if (st.connected) return true;
    }
    return false;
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
    if (await _ensureConnected()) {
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
