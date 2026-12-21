import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/app.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/core/widgets/widgets.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';

void main() {
  Future<SharedPreferences> onboardedPrefs() async {
    SharedPreferences.setMockInitialValues({'tm_auth_mode': 'guest'});
    return SharedPreferences.getInstance();
  }

  testWidgets('phone 360x640 uses bottom NavigationBar without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final prefs = await onboardedPrefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          recentDraftsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(1.3),
          ),
          child: const TailorMasterApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('New Blouse Pattern'), findsOneWidget);
    final err = tester.takeException();
    expect(err, isNull, reason: err?.toString());
  });

  testWidgets('tablet 1024x768 upgrades to left NavigationRail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final prefs = await onboardedPrefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          recentDraftsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const TailorMasterApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Settings switches theme and unit live', (tester) async {
    final prefs = await onboardedPrefs();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          recentDraftsProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const TailorMasterApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('cm'),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('cm'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Atelier Crimson'),
      250,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Atelier Crimson'));
    await tester.pumpAndSettle();

    expect(prefs.getString('tm_theme_id'), StudioThemeId.atelierCrimson.name);
    expect(prefs.getString('tm_display_unit'), 'centimeters');
  });

  testWidgets('TmMeasurementField displays 15.75 in cleanly with keypad', (
    tester,
  ) async {
    var pressed = '';
    var fraction = '';
    await tester.pumpWidget(
      MaterialApp(
        theme: StudioThemeId.royalGold.toThemeData(),
        home: Scaffold(
          body: Column(
            children: [
              const SizedBox(
                width: 180,
                child: TmMeasurementField(
                  label: 'Full Shoulder',
                  valueText: '15.75',
                  unitLabel: 'in',
                  isFocused: true,
                ),
              ),
              TmTailorKeypad(
                onDigit: (d) => pressed = d,
                onBackspace: () {},
                onQuickFraction: (f) => fraction = f,
                onPrev: () {},
                onNext: () {},
                onDone: () {},
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('15.75'), findsOneWidget);
    expect(find.text('in'), findsOneWidget);

    await tester.tap(find.text('7'));
    await tester.tap(find.text('.50'));
    expect(pressed, '7');
    expect(fraction, '.50');
    expect(tester.takeException(), isNull);
  });
}
