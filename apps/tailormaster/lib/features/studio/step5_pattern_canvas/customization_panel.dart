import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../state/studio_session_provider.dart';

/// 4-tab grouped Customization panel hosting all 16+ live drafting parameters
/// (reused inside the phone draggable bottom sheet AND tablet left studio pane).
class CustomizationPanel extends ConsumerStatefulWidget {
  const CustomizationPanel({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  ConsumerState<CustomizationPanel> createState() => _CustomizationPanelState();
}

class _CustomizationPanelState extends ConsumerState<CustomizationPanel> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final doc = ref.watch(computedPatternProvider);
    final settings = ref.watch(appSettingsProvider);
    final fmt = settings.displayFormat;
    final unit = settings.displayUnit;
    final notifier = ref.read(studioSessionProvider.notifier);
    final c = session.customization;
    final p = session.fitPreset;

    double valOr(double? overrideMm, double fallbackMm) =>
        overrideMm ?? fallbackMm;

    final sideSeamMm = valOr(c.sideSeamMm, inchToMm(p.defaultSideSeamIn));
    final hookSeamMm = valOr(
      c.hookSeamMm,
      session.opening == BlouseOpening.backOpen
          ? 0.0
          : inchToMm(p.defaultHookSeamIn),
    );
    final backNeckBroadMm = valOr(c.backNeckBroadMm, inchToMm(3.5));
    final frontNeckBroadMm = valOr(c.frontNeckBroadMm, inchToMm(3.5));
    final frontDartDistMm = valOr(
      c.frontDartDistanceMm,
      doc.computedMetricsMm['apexOffsetX'] ?? inchToMm(3.5),
    );
    final midDartH = valOr(c.middleDartHeightMm, inchToMm(2.5));
    final midDartHalfW = valOr(c.middleDartHalfWidthMm, inchToMm(1.35));
    final hookRiseMm = valOr(c.frontHookSideHeightMm, inchToMm(2.0));
    final pattiHookMm = valOr(c.pattiHookSideHeightMm, inchToMm(4.0));
    final pattiDipMm = valOr(c.pattiStitchSideHeightMm, inchToMm(1.5));
    final capHeightMm = valOr(c.armStitchHeightMm, inchToMm(3.5));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TmSpace.md,
            TmSpace.xs,
            TmSpace.md,
            TmSpace.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Customize Drafting',
                  style: context.tmText.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: notifier.resetCustomization,
                icon: const Icon(Icons.restart_alt, size: 16),
                label: const Text('Reset'),
              ),
            ],
          ),
        ),
        TmFilterChipRow<int>(
          items: const [0, 1, 2, 3],
          selected: _tab,
          labelOf: (i) => const ['Seams', 'Neck', 'Darts', 'Patti & Arm'][i],
          onSelected: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: TmSpace.xs),
        Expanded(
          child: ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(TmSpace.md),
            children: switch (_tab) {
              0 => [
                _ParamStepper(
                  label: 'Side Seam Allowance',
                  valueMm: sideSeamMm,
                  unit: unit,
                  minMm: 0,
                  maxMm: inchToMm(3.5),
                  onChanged: (v) =>
                      notifier.updateCustomization(c.copyWith(sideSeamMm: v)),
                ),
                _ParamStepper(
                  label: 'Hook / Placket Allowance',
                  valueMm: hookSeamMm,
                  unit: unit,
                  minMm: 0,
                  maxMm: inchToMm(1.5),
                  onChanged: (v) =>
                      notifier.updateCustomization(c.copyWith(hookSeamMm: v)),
                ),
                const SizedBox(height: TmSpace.xs),
                Text('Shoulder Shape', style: context.tmText.labelMedium),
                const SizedBox(height: 6),
                Wrap(
                  spacing: TmSpace.xs,
                  children: [
                    for (final s in ShoulderShape.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: c.shoulderShape == s,
                        onSelected: (_) => notifier.updateCustomization(
                          c.copyWith(shoulderShape: s),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: TmSpace.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Front Seam Allowance'),
                  value: c.includeFrontSeamAllowance,
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(includeFrontSeamAllowance: v),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Include Back Seam Allowance'),
                  value: c.includeBackSeamAllowance,
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(includeBackSeamAllowance: v),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Padded Cups (+0.5" bust ease)'),
                  value: c.paddedCups,
                  onChanged: (v) =>
                      notifier.updateCustomization(c.copyWith(paddedCups: v)),
                ),
              ],
              1 => [
                _ParamStepper(
                  label: 'Front Neck Broad',
                  valueMm: frontNeckBroadMm,
                  unit: unit,
                  minMm: inchToMm(2.0),
                  maxMm: inchToMm(5.0),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(frontNeckBroadMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Back Neck Broad',
                  valueMm: backNeckBroadMm,
                  unit: unit,
                  minMm: inchToMm(2.0),
                  maxMm: inchToMm(5.5),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(backNeckBroadMm: v),
                  ),
                ),
                const SizedBox(height: TmSpace.sm),
                _ReadOnlyMetric(
                  label: 'Full Shoulder (from measurements)',
                  valueText: formatWithDisplayFormat(
                    session.measurements.fullShoulderMm,
                    fmt,
                  ),
                ),
                _ReadOnlyMetric(
                  label: 'Effective Half Shoulder (deep-neck adjusted)',
                  valueText: formatWithDisplayFormat(
                    doc.computedMetricsMm['effectiveHalfShoulder'] ?? 0,
                    fmt,
                  ),
                ),
                _ReadOnlyMetric(
                  label: 'Shoulder Slip Reduction Applied',
                  valueText: formatWithDisplayFormat(
                    doc.computedMetricsMm['shoulderReduction'] ?? 0,
                    fmt,
                  ),
                ),
              ],
              2 => [
                _ParamStepper(
                  label: 'Front Dart Distance (Apex Offset)',
                  valueMm: frontDartDistMm,
                  unit: unit,
                  minMm: inchToMm(2.5),
                  maxMm: inchToMm(5.0),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(frontDartDistanceMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Main Dart Height',
                  valueMm: midDartH,
                  unit: unit,
                  minMm: inchToMm(1.5),
                  maxMm: inchToMm(4.0),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(middleDartHeightMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Main Dart Half-Width',
                  valueMm: midDartHalfW,
                  unit: unit,
                  minMm: inchToMm(0.75),
                  maxMm: inchToMm(2.0),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(middleDartHalfWidthMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Front Hook Side Rise',
                  valueMm: hookRiseMm,
                  unit: unit,
                  minMm: 0,
                  maxMm: inchToMm(3.5),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(frontHookSideHeightMm: v),
                  ),
                ),
              ],
              _ => [
                _ParamStepper(
                  label: 'Patti Hook Side Height',
                  valueMm: pattiHookMm,
                  unit: unit,
                  minMm: inchToMm(2.5),
                  maxMm: inchToMm(5.5),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(pattiHookSideHeightMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Patti Curve Dip',
                  valueMm: pattiDipMm,
                  unit: unit,
                  minMm: inchToMm(0.25),
                  maxMm: inchToMm(2.5),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(pattiStitchSideHeightMm: v),
                  ),
                ),
                _ParamStepper(
                  label: 'Sleeve Cap Height (Arm Stitch)',
                  valueMm: capHeightMm,
                  unit: unit,
                  minMm: inchToMm(2.0),
                  maxMm: inchToMm(5.0),
                  onChanged: (v) => notifier.updateCustomization(
                    c.copyWith(armStitchHeightMm: v),
                  ),
                ),
                const SizedBox(height: TmSpace.xs),
                _ReadOnlyMetric(
                  label: 'Solved Armhole Height',
                  valueText: formatWithDisplayFormat(
                    doc.computedMetricsMm['armholeHeight'] ?? 0,
                    fmt,
                  ),
                ),
                _ReadOnlyMetric(
                  label: 'Armhole Total Curve',
                  valueText: formatWithDisplayFormat(
                    doc.computedMetricsMm['totalArmholeArc'] ?? 0,
                    fmt,
                  ),
                ),
                _ReadOnlyMetric(
                  label: 'Sleeve Cap Curve',
                  valueText: formatWithDisplayFormat(
                    doc.computedMetricsMm['sleeveCapArc'] ?? 0,
                    fmt,
                  ),
                ),
              ],
            },
          ),
        ),
      ],
    );
  }
}

class _ParamStepper extends ConsumerWidget {
  const _ParamStepper({
    required this.label,
    required this.valueMm,
    required this.unit,
    required this.minMm,
    required this.maxMm,
    required this.onChanged,
  });

  final String label;
  final double valueMm;
  final DisplayUnit unit;
  final double minMm;
  final double maxMm;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stepMm = unit == DisplayUnit.inches ? inchToMm(0.25) : 5.0;
    final c = context.tmColors;

    return Padding(
      padding: const EdgeInsets.only(bottom: TmSpace.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: TmSpace.sm,
          vertical: TmSpace.xs,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: TmRadius.inputAll,
          border: Border.all(color: c.borderSubtle),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tmText.labelMedium,
                  ),
                  Text(
                    formatDisplayMeasurement(
                      valueMm,
                      unit,
                      useFractions:
                          ref.watch(appSettingsProvider).displayFormat.useFractions,
                    ),
                    style: tmMetricStyle(
                      color: c.inkPrimary,
                      fontSize: 16,
                      mono: true,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Decrease $label',
              onPressed: valueMm - stepMm >= minMm - 0.01
                  ? () => onChanged((valueMm - stepMm).clamp(minMm, maxMm))
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            IconButton(
              tooltip: 'Increase $label',
              onPressed: valueMm + stepMm <= maxMm + 0.01
                  ? () => onChanged((valueMm + stepMm).clamp(minMm, maxMm))
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadOnlyMetric extends StatelessWidget {
  const _ReadOnlyMetric({required this.label, required this.valueText});

  final String label;
  final String valueText;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: TmSpace.xs),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: TmSpace.sm,
          vertical: TmSpace.xs + 2,
        ),
        decoration: BoxDecoration(
          color: c.surfaceMuted,
          borderRadius: TmRadius.inputAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: context.tmText.labelMedium?.copyWith(color: c.inkMuted),
              ),
            ),
            Text(
              valueText,
              style: tmMetricStyle(
                color: c.inkSecondary,
                fontSize: 14,
                mono: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
