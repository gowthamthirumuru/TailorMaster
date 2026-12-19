import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/state/app_settings_provider.dart';
import 'l10n/app_localizations.dart';

/// Root TailorMaster application widget wired to Riverpod, GoRouter, themes,
/// and `gen-l10n`.
class TailorMasterApp extends ConsumerWidget {
  const TailorMasterApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'TailorMaster',
      debugShowCheckedModeBanner: false,
      theme: settings.themeId.toThemeData(),
      routerConfig: router,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
