import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/export_helpers.dart';
import '../output_draft_gate.dart';
import 'lay_plan_pdf_renderer.dart';

/// Visual **Cloth Lay-Plan & Pre-Cut Safety Checker** powered by
/// [nestPatternForRoll] and [runPreCutSanityChecks].
class ClothLayPlanScreen extends ConsumerStatefulWidget {
  const ClothLayPlanScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<ClothLayPlanScreen> createState() => _ClothLayPlanScreenState();
}

class _ClothLayPlanScreenState extends ConsumerState<ClothLayPlanScreen> {
  FabricRollWidth _rollWidth = FabricRollWidth.cloth36In;
  bool _allowRotateStraight = true;
  bool _pdfBusy = false;

  @override
  void initState() {
    super.initState();
    _rollWidth = ref.read(appSettingsProvider).defaultRollWidth;
  }

  Future<void> _printLayPlanPdf(
    PatternDocument doc,
    NestedLayout layout,
    List<PreCutCheckItem> checks,
    DisplayUnit unit,
  ) async {
    setState(() => _pdfBusy = true);
    try {
      await Printing.layoutPdf(
        name: '${sanitizeExportFilename(doc.title)}_LayPlan.pdf',
        onLayout: (_) => generateClothLayPlanPdf(
          document: doc,
          layout: layout,
          rollWidth: _rollWidth,
          safetyChecks: checks,
          unit: unit,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Print failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  Future<void> _shareLayPlanPdf(
    PatternDocument doc,
    NestedLayout layout,
    List<PreCutCheckItem> checks,
    DisplayUnit unit,
  ) async {
    setState(() => _pdfBusy = true);
    try {
      final shareOrigin = shareOriginFor(context);
      final bytes = await generateClothLayPlanPdf(
        document: doc,
        layout: layout,
        rollWidth: _rollWidth,
        safetyChecks: checks,
        unit: unit,
      );
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'application/pdf',
              name: '${sanitizeExportFilename(doc.title)}_LayPlan.pdf',
            ),
          ],
          text:
              '${doc.title} — ${_rollWidth.label} Cloth Lay-Plan (${layout.estimatedMainMeters.toStringAsFixed(2)} m)',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Share failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final displayFormat = settings.displayFormat;
    final c = context.tmColors;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Cloth Lay-Plan & Safety',
      builder: (context, doc, _) {
        final layout = nestPatternForRoll(
          doc,
          rollWidthMm: _rollWidth.widthMm,
          allowRotateStraight: _allowRotateStraight,
          expandQuantities: true,
        );
        final checks = runPreCutSanityChecks(doc);
        final usedText = formatWithDisplayFormat(
          layout.usedLengthMm,
          displayFormat,
        );
        final rollWText = formatWithDisplayFormat(
          layout.rollWidthMm,
          displayFormat,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Cloth Lay-Plan & Safety'),
            actions: [
              IconButton(
                tooltip: 'Print 1-Page Lay-Plan PDF',
                onPressed: _pdfBusy
                    ? null
                    : () => _printLayPlanPdf(
                        doc,
                        layout,
                        checks,
                        settings.displayUnit,
                      ),
                icon: const Icon(Icons.print_outlined),
              ),
              IconButton(
                tooltip: 'Share Lay-Plan PDF',
                onPressed: _pdfBusy
                    ? null
                    : () => _shareLayPlanPdf(
                        doc,
                        layout,
                        checks,
                        settings.displayUnit,
                      ),
                icon: const Icon(Icons.share_outlined),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.all(TmSpace.md),
                children: [
                  // Meterage & Efficiency KPI Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TmSpace.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Cloth Needed',
                            style: context.tmText.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          Wrap(
                            spacing: TmSpace.sm,
                            runSpacing: TmSpace.sm,
                            children: [
                              _MetricTile(
                                label: 'Main Fabric',
                                value:
                                    '${layout.estimatedMainMeters.toStringAsFixed(2)} m',
                                color: c.primary,
                              ),
                              _MetricTile(
                                label: 'Lining (Asthar)',
                                value:
                                    '${layout.estimatedLiningMeters.toStringAsFixed(2)} m',
                                color: c.accentText,
                              ),
                              _MetricTile(
                                label: 'Used Length',
                                value: usedText,
                                color: c.inkPrimary,
                              ),
                              _MetricTile(
                                label: 'Efficiency',
                                value:
                                    '${layout.efficiencyPercent.toStringAsFixed(0)}%',
                                color: c.success,
                              ),
                            ],
                          ),
                          if (layout.hasOverflow) ...[
                            const SizedBox(height: TmSpace.sm),
                            Container(
                              padding: const EdgeInsets.all(TmSpace.xs),
                              decoration: BoxDecoration(
                                color: c.error.withValues(alpha: 0.1),
                                borderRadius: TmRadius.inputAll,
                                border: Border.all(color: c.error),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    size: 18,
                                    color: c.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Piece(s) exceed $rollWText width: '
                                      '${layout.overflowingPieceIds.join(", ")}. '
                                      'Choose wider cloth (44" or 60").',
                                      style: context.tmText.bodySmall?.copyWith(
                                        color: c.error,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),

                  // Roll width selector
                  Wrap(
                    spacing: TmSpace.xs,
                    runSpacing: TmSpace.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final w in FabricRollWidth.values)
                        ChoiceChip(
                          label: Text(w.label),
                          selected: _rollWidth == w,
                          onSelected: (_) => setState(() => _rollWidth = w),
                        ),
                      FilterChip(
                        label: const Text('Rotate straight 90°'),
                        selected: _allowRotateStraight,
                        onSelected: (v) =>
                            setState(() => _allowRotateStraight = v),
                      ),
                    ],
                  ),
                  const SizedBox(height: TmSpace.sm),

                  // Visual scaled Cloth Lay Canvas
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          color: c.surfaceMuted,
                          padding: const EdgeInsets.symmetric(
                            horizontal: TmSpace.sm,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${_rollWidth.label} × $usedText · ${layout.placed.length} physical cuts',
                                  style: context.tmText.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'Amber = 45° Bias',
                                style: context.tmText.labelSmall?.copyWith(
                                  color: c.accentText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final canvasW = math.max(
                              260.0,
                              constraints.maxWidth - 24,
                            );
                            final ratio =
                                layout.usedLengthMm /
                                math.max(1.0, layout.rollWidthMm);
                            final canvasH = (canvasW * ratio).clamp(
                              180.0,
                              520.0,
                            );
                            return Padding(
                              padding: const EdgeInsets.all(12),
                              child: SizedBox(
                                width: canvasW,
                                height: canvasH,
                                child: CustomPaint(
                                  painter: _ClothLayPainter(
                                    layout: layout,
                                    accent: c.accent,
                                    primary: c.primary,
                                    danger: c.error,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: TmSpace.md),

                  // Pre-Cut Tailor Safety Checklist
                  Text(
                    'Pre-Cut Safety Check (${checks.isEmpty ? "All Clear" : "${checks.length} Notes"})',
                    style: context.tmText.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: TmSpace.xs),
                  if (checks.isEmpty)
                    Card(
                      child: ListTile(
                        leading: Icon(Icons.verified_rounded, color: c.success),
                        title: const Text('Ready to Cut Safely'),
                        subtitle: const Text(
                          'Armhole ease, necklines, cutout bridges, and grain rules passed all safety checks.',
                        ),
                      ),
                    )
                  else
                    for (final item in checks)
                      Padding(
                        padding: const EdgeInsets.only(bottom: TmSpace.xs),
                        child: _SafetyCheckCard(item: item),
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

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: TmRadius.inputAll,
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: context.tmText.labelSmall?.copyWith(color: c.inkSecondary),
          ),
          Text(
            value,
            style: tmMetricStyle(color: color, fontSize: 16, mono: true),
          ),
        ],
      ),
    );
  }
}

class _SafetyCheckCard extends StatelessWidget {
  const _SafetyCheckCard({required this.item});

  final PreCutCheckItem item;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final tint = item.isBlocking
        ? c.error
        : (item.isWarning ? const Color(0xFFB45309) : c.primary);
    final icon = item.isBlocking
        ? Icons.error_outline_rounded
        : (item.isWarning
              ? Icons.warning_amber_rounded
              : Icons.info_outline_rounded);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.cardAll,
        side: BorderSide(color: tint.withValues(alpha: 0.45)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(TmSpace.sm),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: tint, size: 20),
            const SizedBox(width: TmSpace.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: context.tmText.titleSmall?.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.message, style: context.tmText.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    'Fix: ${item.fixHint}',
                    style: context.tmText.labelSmall?.copyWith(
                      color: c.inkPrimary,
                      fontWeight: FontWeight.w700,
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
}

class _ClothLayPainter extends CustomPainter {
  const _ClothLayPainter({
    required this.layout,
    required this.accent,
    required this.primary,
    required this.danger,
  });

  final NestedLayout layout;
  final Color accent;
  final Color primary;
  final Color danger;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      size.width / math.max(1.0, layout.rollWidthMm),
      size.height / math.max(1.0, layout.usedLengthMm),
    );
    final clothRect = Rect.fromLTWH(
      0,
      0,
      layout.rollWidthMm * scale,
      layout.usedLengthMm * scale,
    );

    // Cloth background + selvage border
    canvas.drawRect(clothRect, Paint()..color = const Color(0xFFFAF8F5));
    canvas.drawRect(
      clothRect,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Subtle 10 cm grid
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 0.7;
    for (var x = 100.0; x < layout.rollWidthMm; x += 100.0) {
      final sx = x * scale;
      canvas.drawLine(Offset(sx, 0), Offset(sx, clothRect.height), gridPaint);
    }
    for (var y = 100.0; y < layout.usedLengthMm; y += 100.0) {
      final sy = y * scale;
      canvas.drawLine(Offset(0, sy), Offset(clothRect.width, sy), gridPaint);
    }

    for (final p in layout.placed) {
      final rect = Rect.fromLTWH(
        p.positionMm.x * scale,
        p.positionMm.y * scale,
        p.widthMm * scale,
        p.heightMm * scale,
      );
      final isBias = p.piece.grainType == GrainType.crossBias45;
      final fillColor = p.overflowsRoll
          ? danger.withValues(alpha: 0.16)
          : (isBias
                ? accent.withValues(alpha: 0.18)
                : primary.withValues(alpha: 0.11));
      final strokeColor = p.overflowsRoll
          ? danger
          : (isBias ? const Color(0xFFB45309) : primary);

      canvas.drawRect(rect, Paint()..color = fillColor);
      canvas.drawRect(
        rect,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );

      // Fold marker strip on unfolded fold pieces
      if (p.isUnfoldedOnFold) {
        canvas.drawLine(
          Offset(rect.center.dx, rect.top),
          Offset(rect.center.dx, rect.bottom),
          Paint()
            ..color = const Color(0xFFDC2626)
            ..strokeWidth = 1.1,
        );
      }

      if (rect.width > 34 && rect.height > 18) {
        final tp = TextPainter(
          text: TextSpan(
            text: p.displayName,
            style: TextStyle(
              color: strokeColor,
              fontSize: (rect.shortestSide * 0.18).clamp(7.0, 10.5),
              fontWeight: FontWeight.w700,
              fontFamily: 'PlusJakartaSans',
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          maxLines: 2,
          ellipsis: '…',
        )..layout(maxWidth: rect.width - 6);
        tp.paint(
          canvas,
          Offset(
            rect.center.dx - tp.width / 2,
            rect.center.dy - tp.height / 2,
          ),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ClothLayPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.accent != accent ||
      oldDelegate.primary != primary;
}
