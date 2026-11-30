import 'package:material_ui/material_ui.dart';

import '../../core/background.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';

/// Asks to exempt the app from battery optimisation, without which Android
/// (and especially MIUI) stops background reminders. Hidden once granted.
class ReliableRemindersCard extends StatefulWidget {
  const ReliableRemindersCard({super.key});

  @override
  State<ReliableRemindersCard> createState() => _ReliableRemindersCardState();
}

class _ReliableRemindersCardState extends State<ReliableRemindersCard> with WidgetsBindingObserver {
  bool _allowed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check after returning from the system dialog or settings.
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final ok = await Background.instance.isIgnoringBatteryOptimizations();
    if (mounted && ok != _allowed) setState(() => _allowed = ok);
  }

  @override
  Widget build(BuildContext context) {
    if (_allowed) return const SizedBox.shrink();
    final l = context.l10n;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        color: c.warning.withValues(alpha: 0.12),
        child: Row(
          children: [
            Icon(Icons.battery_alert_outlined, color: c.warning),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.reliableTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(l.reliableBody, style: TextStyle(color: c.textSecondary, fontSize: 12, height: 1.35)),
                ],
              ),
            ),
            TextButton(onPressed: Background.instance.requestIgnoreBatteryOptimizations, child: Text(l.allow)),
          ],
        ),
      ),
    );
  }
}
