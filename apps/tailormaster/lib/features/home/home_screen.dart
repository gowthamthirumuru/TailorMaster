import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/state/auth_session_provider.dart';
import '../../core/state/shop_profile_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../data/repositories/database_providers.dart';
import '../../l10n/app_localizations.dart';
import '../studio/state/studio_session_provider.dart';

/// Home Dashboard matching DESIGN_PLAN.md Section 5.2.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final hPad = context.horizontalPadding;
    final auth = ref.watch(authSessionProvider);
    final shop = ref.watch(shopProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const TmBrandMark(size: 32),
            const SizedBox(width: TmSpace.sm),
            Flexible(
              child: Text(
                l10n.appTitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(hPad),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          shop.hasBranding && auth.isAuthenticated
                              ? shop.shopName
                              : l10n.homeGreeting,
                          style: context.tmText.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (auth.isGuest)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: c.selectedTint,
                            borderRadius: TmRadius.pillAll,
                          ),
                          child: Text(
                            'Guest',
                            style: context.tmText.labelSmall?.copyWith(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.sm),
                  _HeroBlouseCard(
                    title: l10n.homeHeroTitle,
                    subtitle: l10n.homeHeroSubtitle,
                    onTap: () {
                      ref.read(studioSessionProvider.notifier).startNew();
                      context.push('/studio/style');
                    },
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Wrap(
                    spacing: TmSpace.xs,
                    runSpacing: TmSpace.xs,
                    children: [
                      _TeaserChip(label: l10n.homeSoonChuridar),
                      _TeaserChip(label: l10n.homeSoonKids),
                    ],
                  ),
                  const SizedBox(height: TmSpace.xl),
                  Text(l10n.homeQuickActions, style: context.tmText.titleLarge),
                  const SizedBox(height: TmSpace.sm),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.table_chart_outlined,
                          label: l10n.homeQuickSizeChart,
                          onTap: () => _showSizeChartPreview(context),
                        ),
                      ),
                      const SizedBox(width: TmSpace.sm),
                      Expanded(
                        child: _QuickActionCard(
                          icon: Icons.auto_awesome_outlined,
                          label: l10n.homeQuickSample,
                          onTap: () {
                            ref
                                .read(studioSessionProvider.notifier)
                                .startNew(size: 36);
                            context.push('/studio/style');
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.xl),
                  Text(l10n.homeRecentDrafts, style: context.tmText.titleLarge),
                  const SizedBox(height: TmSpace.sm),
                  ref
                      .watch(recentDraftsProvider)
                      .when(
                        data: (drafts) {
                          if (drafts.isEmpty) {
                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(TmSpace.lg),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: c.accentSoft,
                                        borderRadius: TmRadius.inputAll,
                                      ),
                                      child: Icon(
                                        Icons.architecture_outlined,
                                        color: c.accentText,
                                      ),
                                    ),
                                    const SizedBox(width: TmSpace.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.homeEmptyTitle,
                                            style: context.tmText.titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            l10n.homeEmptyBody,
                                            style: context.tmText.bodyMedium
                                                ?.copyWith(
                                                  color: c.inkSecondary,
                                                  fontSize: 13,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final d in drafts)
                                Card(
                                  margin: const EdgeInsets.only(
                                    bottom: TmSpace.xs,
                                  ),
                                  child: ListTile(
                                    leading: Icon(
                                      Icons.architecture_outlined,
                                      color: c.primary,
                                    ),
                                    title: Text(d.title),
                                    subtitle: Text(d.templateId),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 14,
                                    ),
                                    onTap: () {
                                      ref
                                          .read(studioSessionProvider.notifier)
                                          .loadFromDraft(d);
                                      context.push('/studio/canvas');
                                    },
                                  ),
                                ),
                            ],
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => TmBanner(
                          tone: TmBannerTone.error,
                          message: 'Could not load drafts: $e',
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showSizeChartPreview(BuildContext context) {
    showTmBottomSheet<void>(
      context: context,
      title: 'Standard Blouse Sizes (28–46)',
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(TmSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TmBanner(
              tone: TmBannerTone.info,
              message:
                  'Full interactive Size 28–46 presets are available inside '
                  'Measurements. All odd sizes auto-interpolate cleanly.',
            ),
            const SizedBox(height: TmSpace.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 38,
                dataRowMinHeight: 36,
                dataRowMaxHeight: 40,
                columns: const [
                  DataColumn(label: Text('Size')),
                  DataColumn(label: Text('Len')),
                  DataColumn(label: Text('Waist')),
                  DataColumn(label: Text('Shoulder')),
                  DataColumn(label: Text('Armhole')),
                ],
                rows: const [
                  DataRow(
                    cells: [
                      DataCell(Text('32"')),
                      DataCell(Text('13.5"')),
                      DataCell(Text('26"')),
                      DataCell(Text('14.0"')),
                      DataCell(Text('15.5"')),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text('36"')),
                      DataCell(Text('14.0"')),
                      DataCell(Text('30"')),
                      DataCell(Text('14.5"')),
                      DataCell(Text('16.5"')),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text('40"')),
                      DataCell(Text('15.0"')),
                      DataCell(Text('34"')),
                      DataCell(Text('15.5"')),
                      DataCell(Text('18.0"')),
                    ],
                  ),
                  DataRow(
                    cells: [
                      DataCell(Text('44"')),
                      DataCell(Text('16.0"')),
                      DataCell(Text('38"')),
                      DataCell(Text('16.5"')),
                      DataCell(Text('19.25"')),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBlouseCard extends StatelessWidget {
  const _HeroBlouseCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: c.primary,
      borderRadius: TmRadius.cardAll,
      child: InkWell(
        borderRadius: TmRadius.cardAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TmSpace.lg),
          child: Row(
            children: [
              const TmBrandMark(size: 48, inverted: true),
              const SizedBox(width: TmSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.tmText.titleLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: context.tmText.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: TmSpace.xs),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeaserChip extends StatelessWidget {
  const _TeaserChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: TmSpace.sm, vertical: 6),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: TmRadius.pillAll,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.lock_outline, size: 13, color: c.inkMuted),
          const SizedBox(width: 4),
          Text(
            label,
            style: context.tmText.labelMedium?.copyWith(color: c.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Card(
      child: InkWell(
        borderRadius: TmRadius.cardAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: c.primary, size: 24),
              const SizedBox(height: TmSpace.xs),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.tmText.titleMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
