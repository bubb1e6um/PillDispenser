import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/notifications.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';
import '../device/device_controller.dart';

class AppSettingsScreen extends ConsumerStatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  ConsumerState<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends ConsumerState<AppSettingsScreen> {
  late final _svc = TextEditingController(text: ref.read(prefsProvider).getString(PrefKeys.bleService) ?? 'FFE0');
  late final _chr = TextEditingController(text: ref.read(prefsProvider).getString(PrefKeys.bleChar) ?? 'FFE1');

  @override
  void dispose() {
    _svc.dispose();
    _chr.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = context.colors;
    final prefs = ref.watch(prefsProvider);
    final notif = prefs.getBool(PrefKeys.notifications) ?? true;

    return Scaffold(
      appBar: AppBar(title: Text(l.appSettings)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionTitle(l.general),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(l.notifications),
                  value: notif,
                  onChanged: (v) async {
                    await prefs.setBool(PrefKeys.notifications, v);
                    if (v) await Notifications.instance.requestPermission();
                    setState(() {});
                  },
                ),
                ListTile(
                  title: Text(l.theme),
                  subtitle: Text(l.themeDarkOnly, style: TextStyle(color: c.textSecondary, fontSize: 12)),
                  trailing: Badge2(l.dark, c.primary),
                ),
              ],
            ),
          ),
          SectionTitle(l.bleUuids),
          Text(l.bleUuidsHint, style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.4)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _svc,
                decoration: InputDecoration(labelText: l.bleService),
                onChanged: (v) => prefs.setString(PrefKeys.bleService, v.trim()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _chr,
                decoration: InputDecoration(labelText: l.bleChar),
                onChanged: (v) => prefs.setString(PrefKeys.bleChar, v.trim()),
              ),
            ),
          ]),
          SectionTitle(l.deviceTitle),
          OutlinedButton(
            onPressed: ref.watch(deviceProvider).device == null
                ? null
                : () async {
                    await ref.read(deviceProvider.notifier).forget();
                    if (context.mounted) showSnack(context, l.deviceForgotten);
                  },
            child: Text(l.forgetDevice),
          ),
          const SizedBox(height: 32),
          Center(child: Text('${l.appName} 0.1.0', style: TextStyle(color: c.textSecondary, fontSize: 12))),
          const SizedBox(height: 4),
          Center(
            child: Text(l.disclaimer, textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}
