import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'device_controller.dart';
import 'device_screen.dart';

/// Servo calibration wizard, following the steps in the firmware README:
/// REST -> angle A -> angle B -> test 5 pills each -> SAVE.
class CalibrationScreen extends ConsumerStatefulWidget {
  const CalibrationScreen({super.key});

  @override
  ConsumerState<CalibrationScreen> createState() => _CalibrationScreenState();
}

class _CalibrationScreenState extends ConsumerState<CalibrationScreen> {
  int _step = 0;
  int? _angle;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _angle = ref.read(deviceProvider).info?.angle;
  }

  /// Sends a command; picks up `OK ANGLE n` / `OK A n` replies.
  Future<bool> _cmd(String command) async {
    setState(() => _busy = true);
    final l = context.l10n;
    try {
      final r = await ref.read(deviceProvider.notifier).send(command);
      final m = RegExp(r'(\d+)\s*$').firstMatch(r.message);
      if (r.ok && m != null) _angle = int.parse(m.group(1)!);
      if (!r.ok && mounted) showSnack(context, l.cmdErr(command, r.message));
      return r.ok;
    } on NotConnected {
      if (mounted) showSnack(context, l.notConnected);
    } catch (e) {
      if (mounted) showSnack(context, l.cmdFailed(command, e.toString()));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return false;
  }

  Widget _jog() {
    final c = context.colors;
    return Column(
      children: [
        Text(_angle == null ? '—' : '$_angle°', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800)),
        Text(context.l10n.currentAngle, style: TextStyle(color: c.textSecondary, fontSize: 12)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final d in [-5, -1, 1, 5])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(60, 44)),
                  onPressed: _busy ? null : () => _cmd('MOVE ${d > 0 ? '+' : ''}$d'),
                  child: Text(d > 0 ? '+$d' : '$d'),
                ),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final connected = ref.watch(deviceProvider).connected;

    Step step(String title, String body, List<Widget> children) => Step(
      title: Text(title),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(body, style: TextStyle(color: c.textSecondary, height: 1.4)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );

    final steps = [
      step(l.calRestTitle, l.calRestBody, [
        OutlinedButton(onPressed: _busy ? null : () => _cmd('REST'), child: Text(l.calGoRest)),
        const SizedBox(height: 12),
        _jog(),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : () async {
          if (await _cmd('SET REST')) setState(() => _step = 1);
        }, child: Text(l.calSetRest)),
      ]),
      step(l.calATitle, l.calABody, [
        _jog(),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : () async {
          if (await _cmd('SET A') && await _cmd('REST')) setState(() => _step = 2);
        }, child: Text(l.calSetA)),
      ]),
      step(l.calBTitle, l.calBBody, [
        _jog(),
        const SizedBox(height: 12),
        FilledButton(onPressed: _busy ? null : () async {
          if (await _cmd('SET B') && await _cmd('REST')) setState(() => _step = 3);
        }, child: Text(l.calSetB)),
      ]),
      step(l.calTestTitle, l.calTestBody, [
        Row(children: [
          Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _cmd('DISPENSE A 5'), child: const Text('A × 5'))),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _cmd('DISPENSE B 5'), child: const Text('B × 5'))),
        ]),
        const SizedBox(height: 12),
        Panel(
          padding: const EdgeInsets.all(12),
          child: Text(l.calTuneTips, style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.5)),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => setState(() => _step = 4), child: Text(l.next)),
      ]),
      step(l.calSaveTitle, l.calSaveBody, [
        FilledButton.icon(
          onPressed: _busy ? null : () async {
            if (await _cmd('SAVE') && context.mounted) {
              await ref.read(deviceProvider.notifier).refreshStatus();
              if (context.mounted) showSnack(context, l.calSaved);
            }
          },
          icon: const Icon(Icons.save_outlined),
          label: Text(l.saveToDevice),
        ),
      ]),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.calibration)),
      body: !connected
          ? const NotConnectedView()
          : Stepper(
              currentStep: _step,
              onStepTapped: (i) => setState(() => _step = i),
              controlsBuilder: (_, _) => const SizedBox.shrink(),
              steps: steps,
            ),
      bottomNavigationBar: connected
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: TextButton.icon(
                  onPressed: () => runCommand(context, ref, 'STOP'),
                  icon: Icon(Icons.stop_circle_outlined, color: c.danger),
                  label: Text(l.emergencyStop, style: TextStyle(color: c.danger)),
                ),
              ),
            )
          : null,
    );
  }
}
