import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/app.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/core/state/auth_session_provider.dart';
import 'package:tailormaster/core/state/shop_profile_provider.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';

void main() {
  testWidgets(
    'new tailor signs up -> fills Shop Profile -> reaches branded Home',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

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

      // Switch to Create Account + Email
      await tester.tap(find.text('Create Account').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Email'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'lakshmi@boutique.in',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tester.ensureVisible(find.text('Create Account').last);
      await tester.tap(find.text('Create Account').last);
      await tester.pumpAndSettle();

      // New user MUST land on Shop Profile Setup page
      expect(find.text('Set Up Your Shop Profile'), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Shop / Boutique Name *'),
        'Lakshmi Designer Boutique',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Master Tailor / Owner Name *'),
        'Lakshmi Devi',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Mobile Number *'),
        '9876543210',
      );
      await tester.scrollUntilVisible(
        find.text('Save & Enter TailorMaster'),
        250,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save & Enter TailorMaster'));
      await tester.pumpAndSettle();

      // Branded Home displays Shop Name
      expect(find.text('Lakshmi Designer Boutique'), findsOneWidget);
      expect(find.text('New Blouse Pattern'), findsOneWidget);
    },
  );

  test(
    'all Settings, Auth Session & Shop Profile persist across app restart',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      // Session 1: write every preference + sign in + save shop profile
      final c1 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      await c1.read(appSettingsProvider.notifier).setDisplayFormat(
        MeasurementDisplayFormat.inchesFraction,
      );
      await c1.read(appSettingsProvider.notifier).setDefaultSideSeamIn(1.5);
      await c1.read(appSettingsProvider.notifier).setDefaultHookSeamIn(0.75);
      await c1
          .read(appSettingsProvider.notifier)
          .setDefaultRollWidth(FabricRollWidth.cloth44In);
      await c1
          .read(appSettingsProvider.notifier)
          .setPreferredCutMode(PreferredCutMode.projector);
      await c1
          .read(appSettingsProvider.notifier)
          .setKeepScreenAwakeInMarking(true);
      await c1.read(appSettingsProvider.notifier).setIncludeRulerOnPdf(false);
      await c1
          .read(appSettingsProvider.notifier)
          .setShowShopBrandingOnExports(false);
      final altTheme = StudioThemeId.values.last;
      await c1
          .read(appSettingsProvider.notifier)
          .setTheme(altTheme);

      await c1.read(authSessionProvider.notifier).signInMock(
        identifier: '+91 9876543210',
        password: 'pass',
        isSignUp: true,
      );
      await c1.read(shopProfileProvider.notifier).saveProfile(
        const TailorShopProfile(
          shopName: 'Kaveri Silk Studio',
          ownerName: 'Kaveri',
          phone: '9876543210',
          city: 'Hyderabad',
        ),
      );
      c1.dispose();

      // Session 2 (brand new ProviderContainer simulating reboot / cold start!)
      final c2 = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(c2.dispose);

      final s = c2.read(appSettingsProvider);
      expect(s.displayFormat, MeasurementDisplayFormat.inchesFraction);
      expect(s.defaultSideSeamIn, 1.5);
      expect(s.defaultHookSeamIn, 0.75);
      expect(s.defaultRollWidth, FabricRollWidth.cloth44In);
      expect(s.preferredCutMode, PreferredCutMode.projector);
      expect(s.keepScreenAwakeInMarking, isTrue);
      expect(s.includeRulerOnPdf, isFalse);
      expect(s.showShopBrandingOnExports, isFalse);
      expect(s.themeId, altTheme);

      final auth = c2.read(authSessionProvider);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.identifier, '+91 9876543210');

      final profile = c2.read(shopProfileProvider);
      expect(profile.isCompleted, isTrue);
      expect(profile.shopName, 'Kaveri Silk Studio');
      expect(profile.city, 'Hyderabad');

      // Signing out preserves Shop Profile for returning login!
      await c2.read(authSessionProvider.notifier).signOut();
      expect(c2.read(authSessionProvider).mode, AuthMode.unauthenticated);

      await c2.read(authSessionProvider.notifier).signInMock(
        identifier: '+91 9876543210',
        password: 'pass',
        isSignUp: false,
      );
      expect(c2.read(shopProfileProvider).isCompleted, isTrue);
      expect(c2.read(shopProfileProvider).shopName, 'Kaveri Silk Studio');
    },
  );
}
