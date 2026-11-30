import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import '../device/device_controller.dart';
import '../history/dose_status_view.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final meds = {for (final m in ref.watch(medicationsProvider).value ?? <Medication>[]) m.slot: m};
    final schedules = (ref.watch(schedulesProvider).value ?? <Schedule>[]).where((s) => s.enabled).toList();
    final logs = ref.watch(logProvider).value ?? <DoseLog>[];
    ref.watch(minuteTickProvider);
    final now = DateTime.now();
    final hasMedicine = meds.values.any((m) => m.name.isNotEmpty);
    final today = DateTime(now.year, now.month, now.day);
    final nowMin = now.hour * 60 + now.minute;
    final todays = schedules.where((s) => (s.weekdays >> (now.weekday - 1)) & 1 == 1).toList();

    DoseLog? logFor(Schedule s) => logs
        .where((e) => e.scheduleId == s.id && e.scheduledAt != null && !e.scheduledAt!.isBefore(today))
        .firstOrNull;
    final next = todays.where((s) => s.minuteOfDay >= nowMin && logFor(s) == null).firstOrNull;

    String medName(String slot) {
      final m = meds[slot];
      return (m == null || m.name.isEmpty) ? l.compartment(slot) : m.name;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [IconButton(onPressed: () => context.push('/settings'), icon: const Icon(Icons.settings_outlined))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const _DeviceCard(),
          SectionTitle(l.nextDose),
          if (next == null)
            Panel(
              child: Row(children: [
                IconTile(Icons.check_circle_outline, color: c.success),
                const SizedBox(width: 12),
                Expanded(child: Text(todays.isEmpty ? l.noDosesToday : l.allDoneToday, style: TextStyle(color: c.textSecondary))),
              ]),
            )
          else
            Panel(
              color: c.primary,
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.medication, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(medName(next.slot), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 2),
                        Text(l.pillsFromSlot(next.count, next.slot), style: TextStyle(color: Colors.white.withValues(alpha: 0.8))),
                      ],
                    ),
                  ),
                  Text(formatMinute(context, next.minuteOfDay),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)),
                ],
              ),
            ),
          SectionTitle(l.todaysDoses,
              trailing: TextButton(onPressed: () => context.go('/schedule'), child: Text(l.edit))),
          if (todays.isEmpty)
            Panel(
              onTap: () => context.push(hasMedicine ? '/schedule/edit' : '/meds/A'),
              child: Row(children: [
                IconTile(hasMedicine ? Icons.add_alarm : Icons.medication_outlined, color: c.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(hasMedicine ? l.addFirstReminder : l.addFirstMedicine)),
                Icon(Icons.chevron_right, color: c.textSecondary),
              ]),
            ),
          for (final s in todays)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Panel(
                onTap: switch (logFor(s)) {
                  final log? when canMarkTaken(log.status) => () => confirmMarkTaken(context, ref, log, medName(s.slot)),
                  _ => null,
                },
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    _SlotDot(color: Color(meds[s.slot]?.color ?? c.primary.toARGB32()), slot: s.slot),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(medName(s.slot), style: const TextStyle(fontWeight: FontWeight.w600)),
                          Text('${formatMinute(context, s.minuteOfDay)} · ${l.pillsCount(s.count)}',
                              style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    if (logFor(s) case final log?)
                      DoseStatusBadge(log.status)
                    else if (s.minuteOfDay < nowMin - 5)
                      DoseStatusBadge('skipped')
                    else
                      Badge2(l.upcoming, c.textSecondary),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlotDot extends StatelessWidget {
  const _SlotDot({required this.color, required this.slot});
  final Color color;
  final String slot;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
    child: Text(slot, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16)),
  );
}

class _DeviceCard extends ConsumerWidget {
  const _DeviceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final c = context.colors;
    final d = ref.watch(deviceProvider);
    final info = d.info;
    final (label, color) = switch (d.status) {
      ConnStatus.connected => (l.connected, c.success),
      ConnStatus.connecting => (l.connecting, c.warning),
      ConnStatus.disconnected => (l.disconnected, c.danger),
    };
    return Panel(
      onTap: () => d.device == null ? context.push('/connect') : context.go('/device'),
      child: Row(
        children: [
          IconTile(Icons.inventory_2_outlined, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d.device?.name ?? l.noDevice, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  [
                    if (info?.firmware != null) 'FW ${info!.firmware}',
                    if (info?.batteryMv != null) '${(info!.batteryMv! / 1000).toStringAsFixed(2)} V',
                    if (d.device == null) l.tapToConnect,
                  ].join(' · '),
                  style: TextStyle(color: c.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ),
          Badge2(label, color),
        ],
      ),
    );
  }
}
