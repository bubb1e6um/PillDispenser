import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'dose_status_view.dart';

/// Share of scheduled doses that were taken. Manual doses don't count,
/// pending ones are not decided yet.
double? adherence(Iterable<DoseLog> logs) {
  var taken = 0, total = 0;
  for (final e in logs) {
    if (e.scheduleId == null || e.status == 'pending') continue;
    total++;
    if (e.status == 'taken') taken++;
  }
  return total == 0 ? null : taken / total;
}

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  int _days = 7;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final all = ref.watch(logProvider).value ?? const <DoseLog>[];
    final meds = {for (final m in ref.watch(medicationsProvider).value ?? const <Medication>[]) m.slot: m};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final since = today.subtract(Duration(days: _days - 1));
    final logs = all.where((e) => !e.at.isBefore(since)).toList();
    final rate = adherence(logs);
    final count = {
      'taken': logs.where((e) => e.status == 'taken').length,
      // A reminder that could not reach the dispenser is a missed dose too.
      'missed': logs.where((e) => e.status == 'missed' || e.status == 'offline').length,
      'error': logs.where((e) => e.status == 'error').length,
    };
    final dateFmt = DateFormat.MMMd();
    final timeFmt = DateFormat.Hm();

    return Scaffold(
      appBar: AppBar(title: Text(l.historyTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: 7, label: Text(l.week)),
              ButtonSegment(value: 30, label: Text(l.month)),
            ],
            selected: {_days},
            onSelectionChanged: (v) => setState(() => _days = v.first),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.adherence, style: TextStyle(color: c.textSecondary)),
                const SizedBox(height: 4),
                Text(rate == null ? '—' : '${(rate * 100).round()}%',
                    style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                _DayBars(logs: logs, days: _days, today: today),
                const SizedBox(height: 12),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  Badge2('${l.statusTaken} ${count['taken']}', c.success),
                  Badge2('${l.statusMissed} ${count['missed']}', c.danger),
                  Badge2('${l.statusError} ${count['error']}', c.danger),
                ]),
              ],
            ),
          ),
          SectionTitle(l.events),
          if (logs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l.noEvents, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary)),
            ),
          for (final e in logs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: canMarkTaken(e.status)
                    ? () => confirmMarkTaken(context, ref, e,
                        (meds[e.slot]?.name.isNotEmpty ?? false) ? meds[e.slot]!.name : l.compartment(e.slot))
                    : null,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    IconTile(DoseStatusView.icon(context, e.status), color: DoseStatusView.color(context, e.status)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${(meds[e.slot]?.name.isNotEmpty ?? false) ? meds[e.slot]!.name : l.compartment(e.slot)} · ${l.pillsCount(e.count)}',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text('${dateFmt.format(e.at)}, ${timeFmt.format(e.at)}',
                              style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    DoseStatusBadge(e.status),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Per-day adherence bars: green share taken, red the rest.
class _DayBars extends StatelessWidget {
  const _DayBars({required this.logs, required this.days, required this.today});
  final List<DoseLog> logs;
  final int days;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bars = <Widget>[];
    for (var i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final dayLogs = logs.where((e) => e.at.year == day.year && e.at.month == day.month && e.at.day == day.day);
      final r = adherence(dayLogs);
      bars.add(Expanded(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: days > 7 ? 1 : 4),
          child: Container(
            height: 64,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(color: c.surfaceRaised, borderRadius: BorderRadius.circular(4)),
            child: r == null
                ? null
                : FractionallySizedBox(
                    heightFactor: r == 0 ? 0.08 : r,
                    widthFactor: 1,
                    child: Container(
                      decoration: BoxDecoration(color: r >= 0.999 ? c.success : (r == 0 ? c.danger : c.warning), borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
          ),
        ),
      ));
    }
    return Row(children: bars);
  }
}

class DoseStatusView {
  static IconData icon(BuildContext context, String s) => DoseStatusBadge.describe(context, s).$3;
  static Color color(BuildContext context, String s) => DoseStatusBadge.describe(context, s).$2;
}
