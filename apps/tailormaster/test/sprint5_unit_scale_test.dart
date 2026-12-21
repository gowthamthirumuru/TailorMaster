import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/outputs/lay_plan/cloth_lay_plan_screen.dart';
import 'package:tailormaster/features/settings/settings_screen.dart';
import 'package:tailormaster/features/studio/state/studio_session_provider.dart';
import 'package:tailormaster/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'Settings switches between Decimal, Tailor Fractions (⅛") & cm cleanly at 1.3x text scale',
    (tester) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: StudioThemeId.royalGold.toThemeData(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('in'), findsOneWidget);
      expect(find.text('⅛" Tape'), findsOneWidget);
      expect(find.text('cm'), findsOneWidget);

      await tester.tap(find.text('⅛" Tape'));
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsProvider).displayFormat,
        MeasurementDisplayFormat.inchesFraction,
      );
      expect(find.textContaining('10¼"'), findsOneWidget);

      await tester.tap(find.text('cm'));
      await tester.pumpAndSettle();
      expect(
        container.read(appSettingsProvider).displayFormat,
        MeasurementDisplayFormat.centimeters,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('ClothLayPlanScreen renders cleanly at 360px & 1.3x text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final container = ProviderContainer();
    addTearDown(container.dispose);
    container
        .read(studioSessionProvider.notifier)
        .updateStyle(family: BlouseFamily.doubleKatori);
    final draftId = container.read(studioSessionProvider).draftId;

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: ClothLayPlanScreen(draftId: draftId),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
