import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/device/calibration_screen.dart';
import '../features/device/connect_screen.dart';
import '../features/device/console_screen.dart';
import '../features/device/device_screen.dart';
import '../features/device/device_settings_screen.dart';
import '../features/history/history_screen.dart';
import '../features/home/home_screen.dart';
import '../features/meds/med_edit_screen.dart';
import '../features/meds/meds_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/schedule/schedule_edit_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/settings/app_settings_screen.dart';
import 'widgets.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/connect',
        builder: (_, s) => ConnectScreen(firstRun: s.uri.queryParameters['first'] == '1'),
      ),
      GoRoute(path: '/settings', builder: (_, _) => const AppSettingsScreen()),
      GoRoute(path: '/meds/:slot', builder: (_, s) => MedEditScreen(slot: s.pathParameters['slot']!)),
      GoRoute(
        path: '/schedule/edit',
        builder: (_, s) => ScheduleEditScreen(
          scheduleId: int.tryParse(s.uri.queryParameters['id'] ?? ''),
          initialSlot: s.uri.queryParameters['slot'],
        ),
      ),
      GoRoute(path: '/device/calibration', builder: (_, _) => const CalibrationScreen()),
      GoRoute(path: '/device/settings', builder: (_, _) => const DeviceSettingsScreen()),
      GoRoute(path: '/device/console', builder: (_, _) => const ConsoleScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _Shell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: '/home', builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/meds', builder: (_, _) => const MedsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/schedule', builder: (_, _) => const ScheduleScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/history', builder: (_, _) => const HistoryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: '/device', builder: (_, _) => const DeviceScreen())]),
        ],
      ),
    ],
  );
});

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l.navHome),
          NavigationDestination(icon: const Icon(Icons.medication_outlined), selectedIcon: const Icon(Icons.medication), label: l.navMeds),
          NavigationDestination(icon: const Icon(Icons.schedule_outlined), selectedIcon: const Icon(Icons.schedule), label: l.navSchedule),
          NavigationDestination(icon: const Icon(Icons.insights_outlined), selectedIcon: const Icon(Icons.insights), label: l.navHistory),
          NavigationDestination(icon: const Icon(Icons.bluetooth_outlined), selectedIcon: const Icon(Icons.bluetooth), label: l.navDevice),
        ],
      ),
    );
  }
}
