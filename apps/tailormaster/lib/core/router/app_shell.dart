import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../responsive/breakpoints.dart';
import '../theme/tokens.dart';

/// Responsive V1 navigation shell:
/// - Bottom `NavigationBar` on phones (`< 840dp`)
/// - Left `NavigationRail` on tablets & desktop (`>= 840dp`)
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sizeClass = context.sizeClass;
    final useRail = sizeClass.usesRail;
    final extendedRail = sizeClass.isLargeDesktop;
    final destinations = [
      (
        label: l10n.navHome,
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
      ),
      (
        label: l10n.navStudio,
        icon: Icons.architecture_outlined,
        selectedIcon: Icons.architecture,
      ),
      (
        label: l10n.navDrafts,
        icon: Icons.folder_copy_outlined,
        selectedIcon: Icons.folder_copy,
      ),
      (
        label: l10n.navCustomers,
        icon: Icons.people_outline,
        selectedIcon: Icons.people,
      ),
    ];

    final content = useRail
        ? Scaffold(
            body: Row(
              children: [
                SafeArea(
                  child: NavigationRail(
                    selectedIndex: navigationShell.currentIndex,
                    onDestinationSelected: _onTap,
                    extended: extendedRail,
                    labelType: extendedRail
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    leading: Padding(
                      padding: const EdgeInsets.symmetric(vertical: TmSpace.sm),
                      child: extendedRail
                          ? const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.design_services_outlined, size: 24),
                                SizedBox(width: 8),
                                Text(
                                  'TailorMaster',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            )
                          : const Icon(
                              Icons.design_services_outlined,
                              size: 28,
                            ),
                    ),
                    destinations: [
                      for (final d in destinations)
                        NavigationRailDestination(
                          icon: Icon(d.icon),
                          selectedIcon: Icon(d.selectedIcon),
                          label: Text(d.label),
                        ),
                    ],
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          )
        : Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onTap,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          );

    // P1-29: Android Back on non-Home tabs switches cleanly back to Home.
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: content,
    );
  }
}
