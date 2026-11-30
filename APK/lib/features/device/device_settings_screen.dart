import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/protocol/device_status.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import 'device_controller.dart';
import 'device_screen.dart';

/// Firmware settings: timing, behaviour. Sends `SET ...` for changed values,
/// then `SAVE`.
class DeviceSettingsScreen extends ConsumerStatefulWidget {
  const DeviceSettingsScreen({super.key});

  @override
  ConsumerState<DeviceSettingsScreen> createState() => _DeviceSettingsScreenState();
}

class _Field {
  const _Field(this.key, this.min, this.max, this.read);
  final String key;
  final int min;
  final int max;
  final int? Function(DeviceStatus) read;
}

class _DeviceSettingsScreenState extends ConsumerState<DeviceSettingsScreen> {
  static final fields = [
    _Field('HOLD', 0, 5000, (s) => s.holdMs),
    _Field('PAUSE', 0, 5000, (s) => s.pauseMs),
    _Field('SPEED', 0, 50, (s) => s.speed),
    _Field('TIMEOUT', 5, 3600, (s) => s.timeoutS),
    _Field('REST', 0, 180, (s) => s.rest),
    _Field('A', 0, 180, (s) => s.angleA),
    _Field('B', 0, 180, (s) => s.angleB),
  ];

  final _ctl = {for (final f in fields) f.key: TextEditingController()};
  bool? _verify;
  bool? _button;
  bool _busy = false;
  DeviceStatus? _loadedFrom;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(deviceProvider.notifier).refreshStatus());
  }

  @override
  void dispose() {
    for (final c in _ctl.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DeviceStatus s) {
    if (identical(_loadedFrom, s)) return;
    _loadedFrom = s;
    for (final f in fields) {
      _ctl[f.key]!.text = f.read(s)?.toString() ?? '';
    }
    _verify = s.verify;
    _button = s.buttonMode;
  }

  Future<void> _apply() async {
    final s = ref.read(deviceProvider).info;
    if (s == null) return;
    final l = context.l10n;
    final cmds = <String>[];
    for (final f in fields) {
      final v = int.tryParse(_ctl[f.key]!.text.trim());
      if (v == null) continue;
      if (v < f.min || v > f.max) {
        showSnack(context, l.outOfRange(f.key, f.min, f.max));
        return;
      }
      if (v != f.read(s)) cmds.add('SET ${f.key} $v');
    }
    if (_verify != null && _verify != s.verify) cmds.add('SET VERIFY ${_verify! ? 1 : 0}');
    if (_button != null && _button != s.buttonMode) cmds.add('SET BUTTON ${_button! ? 1 : 0}');
    cmds.add('SAVE');
    setState(() => _busy = true);
    for (final c in cmds) {
      if (!await runCommand(context, ref, c, quietOk: true)) break;
    }
    _loadedFrom = null;
    await ref.read(deviceProvider.notifier).refreshStatus();
    if (mounted) {
      setState(() => _busy = false);
      showSnack(context, l.settingsSaved);
    }
  }

  Future<void> _simple(String cmd) async {
    setState(() => _busy = true);
    await runCommand(context, ref, cmd);
    _loadedFrom = null;
    await ref.read(deviceProvider.notifier).refreshStatus();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final d = ref.watch(deviceProvider);
    final s = d.info;
    if (s != null) _fill(s);

    final labels = {
      'HOLD': (l.setHold, 'ms'),
      'PAUSE': (l.setPause, 'ms'),
      'SPEED': (l.setSpeed, 'ms/°'),
      'TIMEOUT': (l.setTimeout, 's'),
      'REST': (l.setRest, '°'),
      'A': (l.setA, '°'),
      'B': (l.setB, '°'),
    };

    return Scaffold(
      appBar: AppBar(title: Text(l.deviceSettings)),
      body: !d.connected
          ? const NotConnectedView()
          : s == null
          ? Center(child: Text(l.loading, style: TextStyle(color: c.textSecondary)))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                SectionTitle(l.timing),
                for (final f in fields.take(4)) _numField(f, labels[f.key]!),
                SectionTitle(l.angles),
                for (final f in fields.skip(4)) _numField(f, labels[f.key]!),
                SectionTitle(l.behaviour),
                Panel(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(l.setVerify),
                        subtitle: Text(l.setVerifyHint, style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        value: _verify ?? false,
                        onChanged: (v) => setState(() => _verify = v),
                      ),
                      SwitchListTile(
                        title: Text(l.setButton),
                        subtitle: Text(l.setButtonHint, style: TextStyle(color: c.textSecondary, fontSize: 12)),
                        value: _button ?? false,
                        onChanged: (v) => setState(() => _button = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: _busy ? null : _apply, child: Text(l.saveToDevice)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: _busy ? null : () => _simple('LOAD'), child: Text(l.reload))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: Text(l.factoryReset),
                                  content: Text(l.factoryResetBody),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
                                    FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(88, 44)), onPressed: () => Navigator.pop(c, true), child: Text(l.reset)),
                                  ],
                                ),
                              );
                              if (ok == true) await _simple('RESET');
                            },
                      child: Text(l.factoryReset),
                    ),
                  ),
                ]),
              ],
            ),
    );
  }

  Widget _numField(_Field f, (String, String) label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: _ctl[f.key],
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label.$1,
        suffixText: label.$2,
        helperText: '${f.min}–${f.max}',
      ),
    ),
  );
}
