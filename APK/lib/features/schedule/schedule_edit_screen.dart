import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';

class ScheduleEditScreen extends ConsumerStatefulWidget {
  const ScheduleEditScreen({super.key, this.scheduleId, this.initialSlot});
  final int? scheduleId;

  /// Preselected compartment, e.g. right after adding a medicine.
  final String? initialSlot;

  @override
  ConsumerState<ScheduleEditScreen> createState() => _ScheduleEditScreenState();
}

class _ScheduleEditScreenState extends ConsumerState<ScheduleEditScreen> {
  late String _slot = widget.initialSlot ?? 'A';
  int _minute = 9 * 60;
  int _weekdays = 0x7F;
  int _count = 1;
  bool _enabled = true;
  bool _loaded = false;

  void _load(Schedule s) {
    if (_loaded) return;
    _loaded = true;
    _slot = s.slot;
    _minute = s.minuteOfDay;
    _weekdays = s.weekdays;
    _count = s.count;
    _enabled = s.enabled;
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: _minute ~/ 60, minute: _minute % 60));
    if (t != null) setState(() => _minute = t.hour * 60 + t.minute);
  }

  Future<void> _save() async {
    if (_weekdays == 0) {
      showSnack(context, context.l10n.pickADay);
      return;
    }
    await ref.read(databaseProvider).saveSchedule(SchedulesCompanion(
      id: widget.scheduleId == null ? const Value.absent() : Value(widget.scheduleId!),
      slot: Value(_slot),
      minuteOfDay: Value(_minute),
      weekdays: Value(_weekdays),
      count: Value(_count),
      enabled: Value(_enabled),
    ));
    if (mounted) context.pop();
  }

  Future<void> _delete() async {
    await ref.read(databaseProvider).deleteSchedule(widget.scheduleId!);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    if (widget.scheduleId != null) {
      final s = (ref.watch(schedulesProvider).value ?? const <Schedule>[]).where((s) => s.id == widget.scheduleId).firstOrNull;
      if (s != null) _load(s);
    }
    final meds = {for (final m in ref.watch(medicationsProvider).value ?? const <Medication>[]) m.slot: m};
    final dayNames = MaterialLocalizations.of(context).narrowWeekdays; // Sunday first

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.scheduleId == null ? l.newReminder : l.editReminder),
        actions: [
          if (widget.scheduleId != null) IconButton(onPressed: _delete, icon: Icon(Icons.delete_outline, color: c.danger)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (widget.initialSlot != null && (meds[widget.initialSlot]?.name.isNotEmpty ?? false))
            Text(l.addReminderFor(meds[widget.initialSlot]!.name),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          if (widget.initialSlot == null) ...[
          SectionTitle(l.compartmentLabel),
          SegmentedButton<String>(
            segments: [
              for (final s in ['A', 'B'])
                ButtonSegment(
                  value: s,
                  label: Text((meds[s]?.name.isNotEmpty ?? false) ? '$s · ${meds[s]!.name}' : l.compartment(s)),
                ),
            ],
            selected: {_slot},
            onSelectionChanged: (v) => setState(() => _slot = v.first),
          ),
          ],
          SectionTitle(l.time),
          Panel(
            onTap: _pickTime,
            child: Row(
              children: [
                IconTile(Icons.access_time),
                const SizedBox(width: 14),
                Expanded(child: Text(formatMinute(context, _minute), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800))),
                Icon(Icons.edit_outlined, color: c.textSecondary),
              ],
            ),
          ),
          SectionTitle(l.days),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                _DayChip(
                  label: dayNames[(i + 1) % 7],
                  selected: (_weekdays >> i) & 1 == 1,
                  onTap: () => setState(() => _weekdays ^= 1 << i),
                ),
            ],
          ),
          SectionTitle(l.pillsPerDose),
          Slider(
            value: _count.toDouble(),
            min: 1,
            max: 5,
            divisions: 4,
            label: '$_count',
            onChanged: (v) => setState(() => _count = v.round()),
          ),
          Center(child: Text(l.pillsCount(_count), style: TextStyle(color: c.textSecondary))),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l.enabled),
            value: _enabled,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 42,
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? c.primary : c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.primary : c.border),
        ),
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? c.onPrimary : c.textSecondary)),
      ),
    );
  }
}
