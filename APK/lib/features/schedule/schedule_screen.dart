import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';

String weekdaysLabel(BuildContext context, int mask) {
  final l = context.l10n;
  if (mask & 0x7F == 0x7F) return l.everyDay;
  if (mask & 0x7F == 0x1F) return l.weekdays;
  if (mask & 0x7F == 0x60) return l.weekends;
  final names = MaterialLocalizations.of(context).narrowWeekdays; // Sunday first
  return [for (var i = 0; i < 7; i++) if ((mask >> i) & 1 == 1) names[(i + 1) % 7]].join(' ');
}

class ScheduleScreen extends ConsumerWidget {
  const ScheduleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final schedules = ref.watch(schedulesProvider).value ?? const <Schedule>[];
    final meds = {for (final m in ref.watch(medicationsProvider).value ?? const <Medication>[]) m.slot: m};
    return Scaffold(
      appBar: AppBar(title: Text(l.scheduleTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/schedule/edit'),
        backgroundColor: c.primary,
        foregroundColor: c.onPrimary,
        child: const Icon(Icons.add),
      ),
      body: schedules.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconTile(Icons.alarm_add, size: 72),
                    const SizedBox(height: 20),
                    Text(l.noReminders, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(l.noRemindersHint, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary)),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
              children: [
                Text(l.scheduleHint, style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.4)),
                const SizedBox(height: 12),
                for (final s in schedules)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Panel(
                      onTap: () => context.push('/schedule/edit?id=${s.id}'),
                      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                      child: Row(
                        children: [
                          Text(formatMinute(context, s.minuteOfDay),
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: s.enabled ? null : c.textSecondary)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${(meds[s.slot]?.name.isNotEmpty ?? false) ? meds[s.slot]!.name : l.compartment(s.slot)} · ${l.pillsCount(s.count)}',
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(weekdaysLabel(context, s.weekdays), style: TextStyle(color: c.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ),
                          Switch(
                            value: s.enabled,
                            onChanged: (v) => ref.read(databaseProvider).saveSchedule(
                              s.toCompanion(true).copyWith(enabled: Value(v)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
