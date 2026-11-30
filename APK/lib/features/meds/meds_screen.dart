import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import '../schedule/schedule_screen.dart' show weekdaysLabel;

class MedsScreen extends ConsumerWidget {
  const MedsScreen({super.key});

  /// Warn when fewer pills than this remain.
  static const lowStock = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final meds = ref.watch(medicationsProvider).value ?? const [];
    final schedules = ref.watch(schedulesProvider).value ?? const <Schedule>[];
    return Scaffold(
      appBar: AppBar(title: Text(l.medsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Text(l.medsHint, style: TextStyle(color: c.textSecondary, height: 1.4)),
          const SizedBox(height: 16),
          for (final m in meds)
            if (m.name.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Panel(
                  onTap: () => context.push('/meds/${m.slot}'),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: c.border, width: 1.5),
                        ),
                        child: Icon(Icons.add, color: c.primary, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l.compartment(m.slot), style: TextStyle(color: c.textSecondary, fontSize: 12)),
                            const SizedBox(height: 2),
                            Text(l.addMedicine, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: c.primary)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Panel(
                onTap: () => context.push('/meds/${m.slot}'),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: Color(m.color).withValues(alpha: 0.2), borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.medication_rounded, color: Color(m.color), size: 30),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.compartment(m.slot), style: TextStyle(color: c.textSecondary, fontSize: 12)),
                          const SizedBox(height: 2),
                          Text(m.name.isEmpty ? l.notSet : m.name,
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: m.name.isEmpty ? c.textSecondary : null)),
                          if (m.dosage.isNotEmpty) Text(m.dosage, style: TextStyle(color: c.textSecondary, fontSize: 13)),
                          const SizedBox(height: 6),
                          Builder(builder: (context) {
                            final mine = schedules.where((s) => s.slot == m.slot && s.enabled).toList();
                            return Text(
                              mine.isEmpty
                                  ? l.noScheduleYet
                                  : [for (final s in mine) formatMinute(context, s.minuteOfDay)].join(', ') +
                                      (mine.map((s) => s.weekdays).toSet().length == 1 ? ' · ${weekdaysLabel(context, mine.first.weekdays)}' : ''),
                              style: TextStyle(color: mine.isEmpty ? c.warning : c.primary, fontSize: 12, fontWeight: FontWeight.w600),
                            );
                          }),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('${m.pillsLeft}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        Text(l.pillsLeft, style: TextStyle(color: c.textSecondary, fontSize: 11)),
                        if (m.name.isNotEmpty && m.pillsLeft < lowStock) ...[
                          const SizedBox(height: 4),
                          Badge2(l.lowStock, c.warning),
                        ],
                      ],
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
