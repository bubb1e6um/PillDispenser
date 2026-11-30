import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/transport/device_transport.dart';
import '../../core/widgets.dart';
import 'device_controller.dart';

/// Runs a device command and reports the result in a snackbar.
Future<bool> runCommand(BuildContext context, WidgetRef ref, String command, {bool quietOk = false}) async {
  final l = context.l10n;
  try {
    final r = await ref.read(deviceProvider.notifier).send(command);
    if (context.mounted && (!r.ok || !quietOk)) {
      showSnack(context, r.ok ? l.cmdOk(command) : l.cmdErr(command, r.message));
    }
    return r.ok;
  } on NotConnected {
    if (context.mounted) showSnack(context, l.notConnected);
  } catch (e) {
    if (context.mounted) showSnack(context, l.cmdFailed(command, e.toString()));
  }
  return false;
}

class DeviceScreen extends ConsumerStatefulWidget {
  const DeviceScreen({super.key});

  @override
  ConsumerState<DeviceScreen> createState() => _DeviceScreenState();
}

class _DeviceScreenState extends ConsumerState<DeviceScreen> {
  String _slot = 'A';
  int _count = 1;

  Future<void> _dispense() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.dispenseConfirmTitle),
        content: Text(l.dispenseConfirmBody(_count, _slot)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(88, 44)), onPressed: () => Navigator.pop(c, true), child: Text(l.dispense)),
        ],
      ),
    );
    if (ok == true && mounted) await runCommand(context, ref, 'DISPENSE $_slot $_count');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final d = ref.watch(deviceProvider);
    final info = d.info;
    final connected = d.connected;

    return Scaffold(
      appBar: AppBar(title: Text(l.deviceTitle)),
      body: RefreshIndicator(
        onRefresh: () => ref.read(deviceProvider.notifier).refreshStatus(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconTile(Icons.bluetooth, color: connected ? c.success : c.textSecondary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.device?.name ?? l.noDevice, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            if (d.device != null)
                              Text('${d.device!.kind == TransportKind.ble ? 'BLE' : 'Classic SPP'} · ${d.device!.address}',
                                  style: TextStyle(color: c.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      switch (d.status) {
                        ConnStatus.connected => Badge2(l.connected, c.success),
                        ConnStatus.connecting => Badge2(l.connecting, c.warning),
                        ConnStatus.disconnected => Badge2(l.disconnected, c.danger),
                      },
                    ],
                  ),
                  if (d.error != null && d.device != null && d.status == ConnStatus.disconnected) ...[
                    const SizedBox(height: 8),
                    Text(l.connectFailed(d.device!.name), style: TextStyle(color: c.danger, fontSize: 12)),
                  ],
                  if (info != null) ...[
                    const SizedBox(height: 14),
                    const Divider(),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 18,
                      runSpacing: 10,
                      children: [
                        _Stat(l.firmware, info.firmware ?? '—'),
                        _Stat(l.battery, info.batteryMv == null ? '—' : '${(info.batteryMv! / 1000).toStringAsFixed(2)} V'),
                        _Stat(l.state, info.state ?? '—'),
                        _Stat(l.sensor, info.sensorPill == null ? '—' : (info.sensorPill! ? 'PILL' : 'EMPTY')),
                        if (info.settingsSaved == false) _Stat(l.settings, l.unsaved, color: c.warning),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => context.push('/connect'),
                          child: Text(d.device == null ? l.connectDevice : l.changeDevice),
                        ),
                      ),
                      if (d.device != null) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: connected
                              ? OutlinedButton(onPressed: () => ref.read(deviceProvider.notifier).disconnect(), child: Text(l.disconnect))
                              : FilledButton(
                                  onPressed: d.status == ConnStatus.connecting ? null : () => ref.read(deviceProvider.notifier).connect(d.device!),
                                  child: Text(l.reconnect),
                                ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            SectionTitle(l.manualDispense),
            Panel(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<String>(
                          segments: const [ButtonSegment(value: 'A', label: Text('A')), ButtonSegment(value: 'B', label: Text('B'))],
                          selected: {_slot},
                          onSelectionChanged: (v) => setState(() => _slot = v.first),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton.filledTonal(onPressed: _count > 1 ? () => setState(() => _count--) : null, icon: const Icon(Icons.remove)),
                      SizedBox(width: 32, child: Text('$_count', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                      IconButton.filledTonal(onPressed: _count < 5 ? () => setState(() => _count++) : null, icon: const Icon(Icons.add)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(onPressed: connected ? _dispense : null, icon: const Icon(Icons.medication), label: Text(l.dispense)),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: c.danger),
                    onPressed: connected ? () => runCommand(context, ref, 'STOP') : null,
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: Text(l.emergencyStop),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(child: TextButton(onPressed: connected ? () => runCommand(context, ref, 'CANCEL') : null, child: Text(l.cancelReminder))),
                      Expanded(child: TextButton(onPressed: connected ? () => runCommand(context, ref, 'BEEP') : null, child: Text(l.testBeep))),
                    ],
                  ),
                ],
              ),
            ),
            SectionTitle(l.tools),
            _NavTile(icon: Icons.tune, title: l.calibration, subtitle: l.calibrationHint, onTap: () => context.push('/device/calibration')),
            const SizedBox(height: 8),
            _NavTile(icon: Icons.settings_input_component_outlined, title: l.deviceSettings, subtitle: l.deviceSettingsHint, onTap: () => context.push('/device/settings')),
            const SizedBox(height: 8),
            _NavTile(icon: Icons.terminal, title: l.console, subtitle: l.consoleHint, onTap: () => context.push('/device/console')),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.color});
  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(color: context.colors.textSecondary, fontSize: 11)),
      Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
    ],
  );
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(
      children: [
        IconTile(icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(subtitle, style: TextStyle(color: context.colors.textSecondary, fontSize: 12)),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: context.colors.textSecondary),
      ],
    ),
  );
}
