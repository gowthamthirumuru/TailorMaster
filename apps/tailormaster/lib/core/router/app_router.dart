import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_login_screen.dart';
import '../../features/auth/shop_profile_setup_screen.dart';
import '../../features/customers/customer_detail_screen.dart';
import '../../features/customers/customers_list_screen.dart';
import '../../features/drafts/drafts_library_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/outputs/lay_plan/cloth_lay_plan_screen.dart';
import '../../features/outputs/marking_guide/marking_guide_screen.dart';
import '../../features/outputs/output_hub_screen.dart';
import '../../features/outputs/projector/projector_screen.dart';
import '../../features/outputs/roll_pdf/roll_pdf_screen.dart';
import '../../features/outputs/tiled_pdf/tiled_pdf_screen.dart';
import '../../features/outputs/vector/vector_export_screen.dart';
import '../../features/settings/guides_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/studio/step1_style_builder/style_builder_screen.dart';
import '../../features/studio/step2_sketch_preview/sketch_preview_screen.dart';
import '../../features/studio/step3_customer_link/customer_link_screen.dart';
import '../../features/studio/step4_measurements/measurements_screen.dart';
import '../../features/studio/step5_pattern_canvas/pattern_canvas_screen.dart';
import '../state/auth_session_provider.dart';
import '../state/shop_profile_provider.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

class _AuthAndProfileRefreshListenable extends ChangeNotifier {
  _AuthAndProfileRefreshListenable(Ref ref) {
    ref.listen<AuthSession>(
      authSessionProvider,
      (_, _) => notifyListeners(),
    );
    ref.listen<bool>(
      shopProfileProvider.select((p) => p.isCompleted),
      (_, _) => notifyListeners(),
    );
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthAndProfileRefreshListenable(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refresh,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Page not found')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48),
              const SizedBox(height: 12),
              Text(
                'Route not found: ${state.uri.path}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Return Home'),
              ),
            ],
          ),
        ),
      ),
    ),
    redirect: (context, state) {
      final auth = ref.read(authSessionProvider);
      final profileDone = ref.read(shopProfileProvider).isCompleted;
      final loc = state.matchedLocation;

      if (auth.mode == AuthMode.unauthenticated) {
        return loc == '/auth' ? null : '/auth';
      }
      if (auth.mode == AuthMode.guest) {
        if (loc == '/auth' || loc == '/setup-profile') return '/';
        return null;
      }
      // Authenticated tailor
      if (!profileDone) {
        return loc == '/setup-profile' ? null : '/setup-profile';
      }
      if (loc == '/auth' || loc == '/setup-profile') {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const AuthLoginScreen(),
      ),
      GoRoute(
        path: '/setup-profile',
        builder: (context, state) =>
            const ShopProfileSetupScreen(isInitialSetup: true),
      ),
      GoRoute(
        path: '/settings/shop-profile',
        builder: (context, state) =>
            const ShopProfileSetupScreen(isInitialSetup: false),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/guides',
        builder: (context, state) => const GuidesScreen(),
      ),
      GoRoute(
        path: '/studio/style',
        builder: (context, state) => const StyleBuilderScreen(),
      ),
      GoRoute(
        path: '/studio/preview',
        builder: (context, state) => const SketchPreviewScreen(),
      ),
      GoRoute(
        path: '/studio/customer',
        builder: (context, state) => const CustomerLinkScreen(),
      ),
      GoRoute(
        path: '/studio/measurements',
        builder: (context, state) => const MeasurementsScreen(),
      ),
      GoRoute(
        path: '/studio/canvas',
        builder: (context, state) => const PatternCanvasScreen(),
      ),
      GoRoute(
        path: '/outputs/:draftId',
        builder: (context, state) =>
            OutputHubScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/guide',
        builder: (context, state) =>
            MarkingGuideScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/pdf',
        builder: (context, state) =>
            TiledPdfScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/roll',
        builder: (context, state) =>
            RollPdfScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/projector',
        builder: (context, state) =>
            ProjectorScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/vector',
        builder: (context, state) =>
            VectorExportScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/outputs/:draftId/lay-plan',
        builder: (context, state) =>
            ClothLayPlanScreen(draftId: state.pathParameters['draftId']!),
      ),
      GoRoute(
        path: '/customers/:id',
        builder: (context, state) =>
            CustomerDetailScreen(customerId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/studio',
                builder: (context, state) => const StyleBuilderScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/drafts',
                builder: (context, state) => const DraftsLibraryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                builder: (context, state) => const CustomersListScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
