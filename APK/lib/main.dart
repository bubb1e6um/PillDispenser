import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/notifications.dart';
import 'core/providers.dart';
import 'core/router.dart';
import 'core/theme/app_theme.dart';
import 'features/schedule/reminder_service.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Portrait is locked in AndroidManifest. Do not call SystemChrome here:
  // when an alarm starts the process there is no activity, the platform
  // channel has no handler and the call throws, aborting main().
  final prefs = await SharedPreferences.getInstance();
  await Notifications.instance.init();
  final container = ProviderContainer(overrides: [prefsProvider.overrideWithValue(prefs)]);
  // Start the reminder loop right away, not from a widget: when an alarm
  // starts the process in the background there is no window and no frames.
  container.read(reminderServiceProvider);
  runApp(UncontrolledProviderScope(container: container, child: const PillDispenserApp()));
}

class PillDispenserApp extends ConsumerWidget {
  const PillDispenserApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (c) => AppLocalizations.of(c).appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(AppColors.dark),
      themeMode: ThemeMode.dark,
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
