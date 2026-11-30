import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';

class MedEditScreen extends ConsumerStatefulWidget {
  const MedEditScreen({super.key, required this.slot});
  final String slot;

  @override
  ConsumerState<MedEditScreen> createState() => _MedEditScreenState();
}

class _MedEditScreenState extends ConsumerState<MedEditScreen> {
  static const palette = [0xFF3D7BFF, 0xFF8B5CF6, 0xFF22C55E, 0xFFF59E0B, 0xFFE5383B, 0xFFEC4899, 0xFF14B8A6];

  final _name = TextEditingController();
  final _dosage = TextEditingController();
  int _color = palette.first;
  int _pills = 0;
  bool _loaded = false;

  @override
  void dispose() {
    _name.dispose();
    _dosage.dispose();
    super.dispose();
  }

  void _load(Medication m) {
    if (_loaded) return;
    _loaded = true;
    _name.text = m.name;
    _dosage.text = m.dosage;
    _color = m.color;
    _pills = m.pillsLeft;
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final current = (ref.read(medicationsProvider).value ?? const <Medication>[]).where((m) => m.slot == widget.slot).firstOrNull;
    final isNew = (current?.name.isEmpty ?? true) && name.isNotEmpty;
    await ref.read(databaseProvider).saveMedication(MedicationsCompanion(
      slot: Value(widget.slot),
      name: Value(name),
      dosage: Value(_dosage.text.trim()),
      color: Value(_color),
      pillsLeft: Value(_pills),
    ));
    if (!mounted) return;
    // A newly added medicine goes straight to setting its schedule.
    if (isNew) {
      context.pushReplacement('/schedule/edit?slot=${widget.slot}');
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final m = (ref.watch(medicationsProvider).value ?? const <Medication>[]).where((m) => m.slot == widget.slot).firstOrNull;
    if (m != null) _load(m);
    return Scaffold(
      appBar: AppBar(title: Text(l.compartment(widget.slot))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.medName, prefixIcon: const Icon(Icons.medication_outlined)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dosage,
            decoration: InputDecoration(labelText: l.medDosage, hintText: '250 mg', prefixIcon: const Icon(Icons.scale_outlined)),
          ),
          SectionTitle(l.medColor),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final p in palette)
                GestureDetector(
                  onTap: () => setState(() => _color = p),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Color(p),
                      shape: BoxShape.circle,
                      border: Border.all(color: _color == p ? c.textPrimary : Colors.transparent, width: 3),
                    ),
                  ),
                ),
            ],
          ),
          SectionTitle(l.pillsInCompartment),
          Panel(
            child: Row(
              children: [
                IconButton.filledTonal(onPressed: _pills > 0 ? () => setState(() => _pills--) : null, icon: const Icon(Icons.remove)),
                Expanded(
                  child: Text('$_pills', textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                ),
                IconButton.filledTonal(onPressed: () => setState(() => _pills++), icon: const Icon(Icons.add)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final n in [10, 20, 30])
                ActionChip(label: Text(l.refillPlus(n)), onPressed: () => setState(() => _pills += n)),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(onPressed: _save, child: Text(l.save)),
        ],
      ),
    );
  }
}
