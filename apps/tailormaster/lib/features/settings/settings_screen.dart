import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:printing/printing.dart';

import '../../core/state/app_settings_provider.dart';
import '../../core/theme/studio_themes.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../outputs/tiled_pdf/tiled_pdf_renderer.dart';

/// Settings screen providing live unit switching, default side seam margin,
/// and all 7 studio color themes from DESIGN_PLAN.md.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(TmSpace.md),
        children: [
          Text(l10n.settingsUnitsSection, style: context.tmText.titleMedium),
          const SizedBox(height: TmSpace.xs),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(l10n.settingsUnitLabel),
                  trailing: SegmentedButton<DisplayUnit>(
                    segments: const [
                      ButtonSegment(
                        value: DisplayUnit.inches,
                        label: Text('in'),
                      ),
                      ButtonSegment(
                        value: DisplayUnit.centimeters,
                        label: Text('cm'),
                      ),
                    ],
                    selected: {settings.displayUnit},
                    onSelectionChanged: (s) => notifier.setDisplayUnit(s.first),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(l10n.settingsSideSeamLabel),
                  trailing: SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(value: 1.5, label: Text('1.5"')),
                      ButtonSegment(value: 2.0, label: Text('2.0"')),
                    ],
                    selected: {settings.defaultSideSeamIn},
                    onSelectionChanged: (s) =>
                        notifier.setDefaultSideSeamIn(s.first),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: TmSpace.lg),
          Text(
            l10n.settingsAppearanceSection,
            style: context.tmText.titleMedium,
          ),
          const SizedBox(height: TmSpace.xs),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(TmSpace.sm),
              child: Wrap(
                spacing: TmSpace.xs,
                runSpacing: TmSpace.xs,
                children: [
                  for (final theme in StudioThemeId.values)
                    _ThemeSwatchChip(
                      theme: theme,
                      selected: settings.themeId == theme,
                      onTap: () => notifier.setTheme(theme),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: TmSpace.lg),
          Text('Printer Calibration', style: context.tmText.titleMedium),
          const SizedBox(height: TmSpace.xs),
          Card(
            child: ListTile(
              leading: Icon(Icons.straighten_rounded, color: c.primary),
              title: const Text('Print Calibration Ruler Only'),
              subtitle: const Text(
                '1-page A4 sheet with 2"×2", 5×5 cm squares & steel-ruler strip.',
              ),
              trailing: const Icon(Icons.print_outlined),
              onTap: () async {
                try {
                  await Printing.layoutPdf(
                    name: 'TailorMaster_Calibration_A4.pdf',
                    onLayout: (_) => generateCalibrationRulerPdf(),
                  );
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Could not open calibration print: $e'),
                      ),
                    );
                  }
                }
              },
            ),
          ),
          const SizedBox(height: TmSpace.lg),
          TmButton(
            label: l10n.settingsOnboardingReplay,
            variant: TmButtonVariant.secondary,
            icon: Icons.replay,
            fullWidth: true,
            onPressed: () async {
              await notifier.resetOnboarding();
              if (context.mounted) context.go('/onboarding');
            },
          ),
          const SizedBox(height: TmSpace.lg),
          Text(l10n.settingsAboutSection, style: context.tmText.titleMedium),
          const SizedBox(height: TmSpace.xs),
          Card(
            child: ListTile(
              title: Text(l10n.appTitle),
              subtitle: Text(
                l10n.appTagline,
                style: TextStyle(color: c.inkSecondary),
              ),
              trailing: Text(
                '${l10n.settingsVersionLabel} 1.0.0',
                style: tmMetricStyle(
                  color: c.inkMuted,
                  fontSize: 12,
                  mono: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatchChip extends StatelessWidget {
  const _ThemeSwatchChip({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final StudioThemeId theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: selected ? c.selectedTint : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.pillAll,
        side: BorderSide(
          color: selected ? theme.primary : c.borderSubtle,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: TmRadius.pillAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TmSpace.sm,
            vertical: TmSpace.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: theme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 3),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: theme.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: TmSpace.xs),
              Text(
                theme.label,
                style: context.tmText.labelMedium?.copyWith(
                  color: c.inkPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
