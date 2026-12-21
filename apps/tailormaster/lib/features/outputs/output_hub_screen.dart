import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/state/app_settings_provider.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../studio/state/studio_session_provider.dart';
import 'order_card/order_summary_sheet.dart';
import 'output_draft_gate.dart';

/// Hub presenting all 5 cutting/marking outputs in sequential rollout order.
/// Output #1 (Interactive Step-by-Step Marking Guide) is live in Phase 7.
class OutputHubScreen extends ConsumerWidget {
  const OutputHubScreen({super.key, required this.draftId});

  final String draftId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final fmt = settings.displayFormat;
    final unit = settings.displayUnit;
    final preferred = settings.preferredCutMode;
    final c = context.tmColors;

    return OutputDraftGate(
      draftId: draftId,
      screenTitle: 'Output & Cutting Hub',
      builder: (context, doc, _) {
        final session = ref.watch(studioSessionProvider);
        final allSteps = generateMarkingSteps(doc, unit: unit);
        final doneCount = allSteps
            .where((s) => session.completedMarkingSteps.contains(s.key))
            .length;

        final armholeMm = doc.computedMetricsMm['totalArmholeArc'] ?? 0;
        final capMm = doc.computedMetricsMm['sleeveCapArc'] ?? 0;
        final easeMm = doc.computedMetricsMm['sleeveCapEase'] ?? 0;
        final fitEaseMm = doc.computedMetricsMm['sleeveCapFitEase'] ?? easeMm;
        final gatherMm = doc.computedMetricsMm['sleeveGatherAllowance'] ?? 0;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Output & Cutting Hub'),
            actions: [
              IconButton(
                tooltip: 'Customer Order Card',
                onPressed: () => showOrderSummarySheet(
                  context,
                  doc: doc,
                  draftId: draftId,
                ),
                icon: const Icon(Icons.badge_outlined),
              ),
              if (session.isDirty)
                IconButton(
                  tooltip: 'Save Draft',
                  onPressed: () async {
                    await ref.read(studioSessionProvider.notifier).saveDraft();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pattern draft saved offline.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.save_outlined),
                ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.sizeClass.usesSplitPane ? 1020 : 720,
              ),
              child: ListView(
                padding: const EdgeInsets.all(TmSpace.md),
                children: [
                  // Draft header card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TmSpace.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            session.title,
                            style: context.tmText.titleLarge?.copyWith(
                              color: c.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${doc.pieces.length} pattern pieces · '
                            '${session.hasPatti ? "With Patti" : "Without Patti"} · '
                            '${session.opening.label}',
                            style: context.tmText.bodyMedium?.copyWith(
                              color: c.inkSecondary,
                            ),
                          ),
                          const SizedBox(height: TmSpace.sm),
                          TmFitBadge(
                            status: doc.hasErrors
                                ? TmFitStatus.mismatch
                                : (doc.hasWarnings
                                      ? TmFitStatus.warning
                                      : TmFitStatus.optimal),
                            label: gatherMm > 1.0
                                ? 'Armhole ${formatWithDisplayFormat(armholeMm, fmt, fractionDigits: 1)} ↔ '
                                      'Cap ${formatWithDisplayFormat(capMm, fmt, fractionDigits: 1)} '
                                      '(+${formatWithDisplayFormat(fitEaseMm, fmt, fractionDigits: 2)} ease · '
                                      '+${formatWithDisplayFormat(gatherMm, fmt, fractionDigits: 1)} gather)'
                                : 'Armhole ${formatWithDisplayFormat(armholeMm, fmt, fractionDigits: 1)} ↔ '
                                      'Cap ${formatWithDisplayFormat(capMm, fmt, fractionDigits: 1)} '
                                      '(+${formatWithDisplayFormat(easeMm, fmt, fractionDigits: 2)})',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.md),
                  Text(
                    'Choose Output Method',
                    style: context.tmText.titleMedium?.copyWith(
                      color: c.inkPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: TmSpace.xs),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final cards = [
                        _OutputOptionCard(
                          number: '01',
                          title: 'Step-by-Step Marking Guide',
                          subtitle: doneCount > 0
                              ? 'Zero-hardware chalk transfer · $doneCount / ${allSteps.length} steps done'
                              : 'Transfer directly onto cloth or paper with tape & chalk — no printer needed.',
                          icon: Icons.edit_note_rounded,
                          badgeLabel: preferred == PreferredCutMode.guide
                              ? 'PREFERRED · READY'
                              : 'READY',
                          isLive: true,
                          onTap: () => context.push('/outputs/$draftId/guide'),
                        ),
                        _OutputOptionCard(
                          number: '02',
                          title: 'Tiled A4 / A3 PDF (100% Scale)',
                          subtitle:
                              'Printable sheets with tape-registration marks & 2" × 2" ruler check.',
                          icon: Icons.picture_as_pdf_outlined,
                          badgeLabel: preferred == PreferredCutMode.pdfTiled
                              ? 'PREFERRED · READY'
                              : 'READY',
                          isLive: true,
                          onTap: () => context.push('/outputs/$draftId/pdf'),
                        ),
                        _OutputOptionCard(
                          number: '03',
                          title: 'A0 / 24" Roll Wide-Format PDF',
                          subtitle:
                              'Nested single-sheet copy-shop layout with fabric meterage estimate.',
                          icon: Icons.view_quilt_outlined,
                          badgeLabel: 'READY',
                          isLive: true,
                          onTap: () => context.push('/outputs/$draftId/roll'),
                        ),
                        _OutputOptionCard(
                          number: '04',
                          title: 'Projector Cutting Mode',
                          subtitle:
                              '4-corner keystone calibration, wake-lock & dark/light/neon palettes.',
                          icon: Icons.videocam_outlined,
                          badgeLabel: preferred == PreferredCutMode.projector
                              ? 'PREFERRED · READY'
                              : 'READY',
                          isLive: true,
                          onTap: () =>
                              context.push('/outputs/$draftId/projector'),
                        ),
                        _OutputOptionCard(
                          number: '05',
                          title: 'Plotter & Laser Exports (.plt, .dxf, .svg)',
                          subtitle:
                              'ASTM D6673 layered CAD files ready for industrial cutters.',
                          icon: Icons.precision_manufacturing_outlined,
                          badgeLabel: preferred == PreferredCutMode.plotter
                              ? 'PREFERRED · READY'
                              : 'READY',
                          isLive: true,
                          onTap: () => context.push('/outputs/$draftId/vector'),
                        ),
                        _OutputOptionCard(
                          number: '06',
                          title: 'Cloth Lay-Plan & Pre-Cut Safety',
                          subtitle:
                              'Visual 36"/44"/60" cloth layout, lining yardage & tailor safety checks.',
                          icon: Icons.grid_view_rounded,
                          badgeLabel: 'NEW · SAFETY',
                          isLive: true,
                          onTap: () =>
                              context.push('/outputs/$draftId/lay-plan'),
                        ),
                      ];
                      if (constraints.maxWidth >= 720) {
                        final cardW = (constraints.maxWidth - TmSpace.sm) / 2;
                        return Wrap(
                          spacing: TmSpace.sm,
                          runSpacing: TmSpace.sm,
                          children: [
                            for (final card in cards)
                              SizedBox(width: cardW, child: card),
                          ],
                        );
                      }
                      return Column(
                        children: [
                          for (var i = 0; i < cards.length; i++) ...[
                            if (i > 0) const SizedBox(height: TmSpace.xs),
                            cards[i],
                          ],
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: TmSpace.lg),
                  TmButton(
                    label: 'Open Step-by-Step Marking Guide',
                    icon: Icons.play_arrow_rounded,
                    fullWidth: true,
                    onPressed: () => context.push('/outputs/$draftId/guide'),
                  ),
                  const SizedBox(height: TmSpace.xs),
                  TmButton(
                    label: 'Back to Pattern Canvas',
                    variant: TmButtonVariant.secondary,
                    icon: Icons.architecture_outlined,
                    fullWidth: true,
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OutputOptionCard extends StatelessWidget {
  const _OutputOptionCard({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeLabel,
    required this.isLive,
    this.onTap,
  });

  final String number;
  final String title;
  final String subtitle;
  final IconData icon;
  final String badgeLabel;
  final bool isLive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    return Card(
      color: isLive ? c.surface : c.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.cardAll,
        side: BorderSide(
          color: isLive ? c.accent.withValues(alpha: 0.7) : c.borderSubtle,
          width: isLive ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: TmRadius.cardAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isLive ? c.selectedTint : c.surface,
                  borderRadius: TmRadius.inputAll,
                ),
                child: Icon(icon, color: isLive ? c.primary : c.inkMuted),
              ),
              const SizedBox(width: TmSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: TmSpace.xs,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          number,
                          style: context.tmText.labelSmall?.copyWith(
                            fontFamily: 'JetBrainsMono',
                            color: isLive ? c.accentText : c.inkMuted,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: isLive
                                ? c.success.withValues(alpha: 0.14)
                                : c.borderSubtle.withValues(alpha: 0.5),
                            borderRadius: TmRadius.pillAll,
                          ),
                          child: Text(
                            badgeLabel,
                            style: context.tmText.labelSmall?.copyWith(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: isLive ? c.success : c.inkSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: context.tmText.titleSmall?.copyWith(
                        color: isLive ? c.inkPrimary : c.inkSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: context.tmText.bodySmall?.copyWith(
                        color: isLive ? c.inkSecondary : c.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLive)
                Icon(Icons.chevron_right_rounded, color: c.primary)
              else
                Icon(Icons.lock_outline_rounded, size: 18, color: c.inkMuted),
            ],
          ),
        ),
      ),
    );
  }
}
