import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pill_dispenser/core/db/database.dart';
import 'package:pill_dispenser/core/providers.dart';
import 'package:pill_dispenser/core/router.dart';
import 'package:pill_dispenser/core/theme/app_theme.dart';
import 'package:pill_dispenser/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders every screen once (no device connected) to catch layout errors.
void main() {
  const routes = [
    '/onboarding',
    '/home',
    '/meds',
    '/meds/A',
    '/schedule',
    '/schedule/edit',
    '/schedule/edit?id=1',
    '/history',
    '/device',
    '/device/calibration',
    '/device/settings',
    '/device/console',
    '/settings',
  ];

  for (final route in routes) {
    testWidgets('renders $route', (tester) async {
      SharedPreferences.setMockInitialValues({PrefKeys.onboardingDone: true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase(NativeDatabase.memory());
      await db.saveSchedule(SchedulesCompanion.insert(slot: 'A', minuteOfDay: 8 * 60, count: const Value(2)));
      await db.saveMedication(const MedicationsCompanion(slot: Value('A'), name: Value('Amoxicillin'), pillsLeft: Value(3)));
      await db.addLog(DoseLogsCompanion.insert(slot: 'A', at: DateTime.now(), status: 'taken', scheduleId: const Value(1)));
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 2.75;
      addTearDown(tester.view.reset);

      final container = ProviderContainer(overrides: [
        prefsProvider.overrideWithValue(prefs),
        databaseProvider.overrideWithValue(db),
      ]);
      addTearDown(container.dispose);
      final router = container.read(routerProvider);

      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: buildTheme(AppColors.dark),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ));
      router.go(route);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
      expect(find.byType(Scaffold), findsWidgets);

      // Unmount so drift stream timers settle. The in-memory database is
      // not closed: close() waits on timers the fake-async zone never runs.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    }, timeout: const Timeout(Duration(seconds: 30)));
  }
}
