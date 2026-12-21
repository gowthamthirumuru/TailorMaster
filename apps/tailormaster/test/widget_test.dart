import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tailormaster/app.dart';
import 'package:tailormaster/core/state/app_settings_provider.dart';
import 'package:tailormaster/data/repositories/database_providers.dart';

void main() {
  testWidgets(
    'first launch opens Auth Login and Guest Login skips profile setup to Home',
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

      // Opens straight to Auth UI (old unit/cut-mode intro removed!)
      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Continue as Guest'), findsOneWidget);
      expect(find.text('Pick your measurement unit'), findsNothing);

      // Guest skips Shop Profile Setup and lands directly on Home
      await tester.ensureVisible(find.text('Continue as Guest'));
      await tester.tap(find.text('Continue as Guest'));
      await tester.pumpAndSettle();

      expect(find.text('New Blouse Pattern'), findsOneWidget);
      expect(find.text('Guest'), findsOneWidget);
    },
  );
}
