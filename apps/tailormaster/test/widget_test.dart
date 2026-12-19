import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/app.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';

void main() {
  testWidgets('first launch opens onboarding and enters Home on finish', (
    tester,
  ) async {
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

    expect(find.text('Pick your measurement unit'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('How do you cut your patterns?'), findsOneWidget);
    await tester.tap(find.text('Start First Pattern'));
    await tester.pumpAndSettle();

    expect(find.text('New Blouse Pattern'), findsOneWidget);
  });
}
