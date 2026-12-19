import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../state/studio_session_provider.dart';

/// Temporary Phase 4 pattern summary screen replaced by the full zoomable
/// vector CAD canvas + Customization bottom sheet in Phase 6.
class PatternSummaryScreen extends ConsumerWidget {
  const PatternSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doc = ref.watch(computedPatternProvider);
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final c = context.tmColors;

    final armholeMm = doc.computedMetricsMm['totalArmholeArc'] ?? 0;
    final capMm = doc.computedMetricsMm['sleeveCapArc'] ?? 0;
    final easeMm = doc.computedMetricsMm['sleeveCapEase'] ?? 0;

    return Scaffold(
      appBar: AppBar(title: Text(doc.title)),
      body: ListView(
        padding: const EdgeInsets.all(TmSpace.md),
        children: [
          TmFitBadge(
            status: doc.hasErrors
                ? TmFitStatus.mismatch
                : (doc.hasWarnings ? TmFitStatus.warning : TmFitStatus.optimal),
            label:
                'Armhole ${formatMeasurement(armholeMm, unit)} ↔ '
                'Cap ${formatMeasurement(capMm, unit)} '
                '(+${formatMeasurement(easeMm, unit)} ease)',
          ),
          const SizedBox(height: TmSpace.md),
          const TmBanner(
            tone: TmBannerTone.success,
            title: 'Draft saved offline!',
            message:
                'Phase 6 replaces this summary with the full zoomable CAD '
                'Pattern Canvas, rulers, layers, and live Customization sheet.',
          ),
          const SizedBox(height: TmSpace.md),
          Text(
            'Generated Pattern Pieces (${doc.pieces.length})',
            style: context.tmText.titleLarge,
          ),
          const SizedBox(height: TmSpace.xs),
          for (final piece in doc.pieces) ...[
            Card(
              margin: const EdgeInsets.only(bottom: TmSpace.xs),
              child: ListTile(
                leading: Icon(Icons.check_box_outlined, color: c.primary),
                title: Text(piece.name),
                subtitle: Text(
                  '${piece.cutInstruction} · '
                  '${formatMeasurement(piece.boundingBox().width, unit)} × '
                  '${formatMeasurement(piece.boundingBox().height, unit)}',
                ),
                trailing: Text(
                  piece.grainType == GrainType.crossBias45
                      ? '45° BIAS'
                      : 'STRAIGHT',
                  style: context.tmText.labelSmall?.copyWith(
                    color: c.accentText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
