import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/database.dart';
import '../../core/providers.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets.dart';

/// Statuses the user can correct to "taken" (they took the pill by hand).
bool canMarkTaken(String status) => status == 'missed' || status == 'offline' || status == 'pending';

/// Asks "Did you take it?" and marks the log entry as taken.
Future<void> confirmMarkTaken(BuildContext context, WidgetRef ref, DoseLog log, String name) async {
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(l.markTakenTitle),
      content: Text(l.markTakenBody(name)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(style: FilledButton.styleFrom(minimumSize: const Size(88, 44)), onPressed: () => Navigator.pop(c, true), child: Text(l.markTaken)),
      ],
    ),
  );
  if (ok != true) return;
  await ref.read(databaseProvider).setLogStatus(log.id, 'taken');
  if (context.mounted) showSnack(context, l.markedTaken);
}

/// Badge for a dose log status (see `DoseStatus`), plus `skipped` for a
/// past dose with no log entry.
class DoseStatusBadge extends StatelessWidget {
  const DoseStatusBadge(this.status, {super.key});
  final String status;

  @override
  Widget build(BuildContext context) {
    final (text, color, icon) = describe(context, status);
    return Badge2(text, color, icon: icon);
  }

  static (String, Color, IconData) describe(BuildContext context, String status) {
    final l = context.l10n;
    final c = context.colors;
    return switch (status) {
      'taken' => (l.statusTaken, c.success, Icons.check),
      'missed' => (l.statusMissed, c.danger, Icons.close),
      'error' => (l.statusError, c.danger, Icons.error_outline),
      'manual' => (l.statusManual, c.primary, Icons.touch_app_outlined),
      'offline' => (l.statusOffline, c.warning, Icons.bluetooth_disabled),
      'pending' => (l.statusPending, c.warning, Icons.notifications_active_outlined),
      _ => (l.statusSkipped, c.textSecondary, Icons.remove),
    };
  }
}
