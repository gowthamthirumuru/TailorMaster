import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../core/state/app_settings_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../l10n/app_localizations.dart';

/// 2-step lightweight first-run onboarding from DESIGN_PLAN.md.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;

  Future<void> _finish() async {
    await ref.read(appSettingsProvider.notifier).completeOnboarding();
    if (mounted) context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(TmSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const TmBrandMark(size: 36),
                      const SizedBox(width: TmSpace.sm),
                      Expanded(
                        child: Text(
                          l10n.appTitle,
                          style: context.tmText.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: _finish,
                        child: Text(l10n.onboardingSkip),
                      ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _ProgressBarSegment(
                          active: true,
                          color: c.primary,
                        ),
                      ),
                      const SizedBox(width: TmSpace.xs),
                      Expanded(
                        child: _ProgressBarSegment(
                          active: _step == 1,
                          color: c.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.xl),
                  Expanded(
                    child: SingleChildScrollView(
                      child: AnimatedSwitcher(
                        duration: TmMotion.base,
                        child: _step == 0
                            ? _StepUnits(
                                key: const ValueKey('units'),
                                settings: settings,
                                onUnitChanged: notifier.setDisplayUnit,
                                onSideSeamChanged:
                                    notifier.setDefaultSideSeamIn,
                              )
                            : _StepCutMode(
                                key: const ValueKey('cut_mode'),
                                selected: settings.preferredCutMode,
                                onSelected: notifier.setPreferredCutMode,
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.md),
                  Row(
                    children: [
                      if (_step == 1) ...[
                        Expanded(
                          child: TmButton(
                            label: 'Back',
                            variant: TmButtonVariant.secondary,
                            onPressed: () => setState(() => _step = 0),
                          ),
                        ),
                        const SizedBox(width: TmSpace.sm),
                      ],
                      Expanded(
                        flex: 2,
                        child: TmButton(
                          label: _step == 0
                              ? l10n.onboardingNext
                              : l10n.onboardingStart,
                          trailingIcon: Icons.arrow_forward,
                          fullWidth: true,
                          onPressed: _step == 0
                              ? () => setState(() => _step = 1)
                              : _finish,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressBarSegment extends StatelessWidget {
  const _ProgressBarSegment({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: TmMotion.fast,
      height: 4,
      decoration: BoxDecoration(
        color: active ? color : context.tmColors.borderSubtle,
        borderRadius: TmRadius.pillAll,
      ),
    );
  }
}

class _StepUnits extends StatelessWidget {
  const _StepUnits({
    super.key,
    required this.settings,
    required this.onUnitChanged,
    required this.onSideSeamChanged,
  });

  final AppSettings settings;
  final ValueChanged<DisplayUnit> onUnitChanged;
  final ValueChanged<double> onSideSeamChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onboardingStep1Title, style: context.tmText.displaySmall),
        const SizedBox(height: TmSpace.xs),
        Text(
          l10n.onboardingStep1Body,
          style: context.tmText.bodyMedium?.copyWith(color: c.inkSecondary),
        ),
        const SizedBox(height: TmSpace.lg),
        Row(
          children: [
            Expanded(
              child: _OptionTile(
                title: l10n.onboardingUnitInches,
                subtitle: 'e.g. 15.50 in',
                selected: settings.displayUnit == DisplayUnit.inches,
                onTap: () => onUnitChanged(DisplayUnit.inches),
              ),
            ),
            const SizedBox(width: TmSpace.sm),
            Expanded(
              child: _OptionTile(
                title: l10n.onboardingUnitCm,
                subtitle: 'e.g. 39.37 cm',
                selected: settings.displayUnit == DisplayUnit.centimeters,
                onTap: () => onUnitChanged(DisplayUnit.centimeters),
              ),
            ),
          ],
        ),
        const SizedBox(height: TmSpace.xl),
        Text(l10n.onboardingDefaultMargin, style: context.tmText.titleMedium),
        const SizedBox(height: TmSpace.sm),
        Row(
          children: [
            for (final margin in const [1.5, 2.0]) ...[
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: margin == 1.5 ? TmSpace.sm : 0,
                  ),
                  child: _OptionTile(
                    title: '${margin.toStringAsFixed(1)}"',
                    subtitle: margin == 2.0
                        ? 'Recommended reserve'
                        : 'Compact reserve',
                    selected: settings.defaultSideSeamIn == margin,
                    onTap: () => onSideSeamChanged(margin),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _StepCutMode extends StatelessWidget {
  const _StepCutMode({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final PreferredCutMode selected;
  final ValueChanged<PreferredCutMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final options = [
      (
        mode: PreferredCutMode.guide,
        icon: Icons.straighten,
        title: l10n.cutModeGuide,
        desc: l10n.cutModeGuideDesc,
      ),
      (
        mode: PreferredCutMode.pdfTiled,
        icon: Icons.print_outlined,
        title: l10n.cutModePdf,
        desc: l10n.cutModePdfDesc,
      ),
      (
        mode: PreferredCutMode.plotter,
        icon: Icons.precision_manufacturing_outlined,
        title: l10n.cutModePlotter,
        desc: l10n.cutModePlotterDesc,
      ),
      (
        mode: PreferredCutMode.projector,
        icon: Icons.cast_connected_outlined,
        title: l10n.cutModeProjector,
        desc: l10n.cutModeProjectorDesc,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.onboardingStep2Title, style: context.tmText.displaySmall),
        const SizedBox(height: TmSpace.xs),
        Text(
          l10n.onboardingStep2Body,
          style: context.tmText.bodyMedium?.copyWith(color: c.inkSecondary),
        ),
        const SizedBox(height: TmSpace.lg),
        for (final opt in options) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: TmSpace.sm),
            child: _OptionTile(
              icon: opt.icon,
              title: opt.title,
              subtitle: opt.desc,
              selected: selected == opt.mode,
              onTap: () => onSelected(opt.mode),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: selected ? c.selectedTint : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.cardAll,
        side: BorderSide(
          color: selected ? c.borderStrong : c.borderSubtle,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: TmRadius.cardAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: selected ? c.primary : c.inkSecondary),
                const SizedBox(width: TmSpace.sm),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.tmText.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.tmText.labelMedium?.copyWith(
                        color: c.inkSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle, color: c.success, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
