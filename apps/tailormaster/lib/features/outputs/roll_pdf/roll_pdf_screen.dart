import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/export_helpers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/database_providers.dart';
import '../output_draft_gate.dart';
import '../tiled_pdf/tiled_pdf_renderer.dart';
import 'roll_pdf_renderer.dart';

/// Output #3 — Continuous nested Roll PDF (`A0` / `24"` / `36"` / `44"` / `60"`)
/// with live fabric yardage / meterage estimator.
class RollPdfScreen extends ConsumerStatefulWidget {
  const RollPdfScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<RollPdfScreen> createState() => _RollPdfScreenState();
}

class _RollPdfScreenState extends ConsumerState<RollPdfScreen> {
  FabricRollWidth _roll = FabricRollWidth.cloth36In;
  bool _allowRotate = false;
  bool _busy = false;

  Future<void> _log(String action, NestedLayout layout) async {
    try {
      await ref
          .read(tailorRepositoryProvider)
          .logExport(
            draftId: widget.draftId,
            format: 'pdf_roll_${_roll.name}',
            settings: {
              'action': action,
              'rollWidthMm': layout.rollWidthMm,
              'usedLengthMm': layout.usedLengthMm,
              'mainMeters': layout.estimatedMainMeters,
            },
          );
    } catch (e) {
      debugPrint('TailorMaster: could not log roll PDF export: $e');
    }
  }

  Future<void> _print(PatternDocument doc, NestedLayout layout) async {
    setState(() => _busy = true);
    try {
      final unit = ref.read(appSettingsProvider).displayUnit;
      final stem = sanitizeExportFilename(doc.title);
      await Printing.layoutPdf(
        name: '${stem}_${_roll.name}_roll.pdf',
        onLayout: (_) =>
            generateRollPatternPdf(document: doc, layout: layout, unit: unit),
      );
      await _log('print', layout);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open print dialog: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _share(PatternDocument doc, NestedLayout layout) async {
    setState(() => _busy = true);
    try {
      final unit = ref.read(appSettingsProvider).displayUnit;
      final shareOrigin = shareOriginFor(context);
      final bytes = await generateRollPatternPdf(
        document: doc,
        layout: layout,
        unit: unit,
      );
      final stem = sanitizeExportFilename(doc.title);
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [
            XFile.fromData(
              bytes,
              mimeType: 'application/pdf',
              name: '${stem}_${_roll.name}_roll_100pct.pdf',
            ),
          ],
          text:
              '${doc.title} — Continuous ${_roll.label} Roll PDF (100% scale, ~${layout.estimatedMainMeters.toStringAsFixed(2)} m).',
        ),
      );
      await _log('share', layout);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not share roll PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printRulerTest() async {
    setState(() => _busy = true);
    try {
      await Printing.layoutPdf(
        name: 'TailorMaster_1Min_Ruler_Test.pdf',
        onLayout: (_) => generateCalibrationRulerPdf(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open ruler test: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Roll PDF & Yardage',
      builder: (context, doc, _) {
        final layout = nestPatternForRoll(
          doc,
          rollWidthMm: _roll.widthMm,
          allowRotateStraight: _allowRotate,
        );

        final previewCard = Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: TmSpace.sm,
                  vertical: TmSpace.xs,
                ),
                color: c.surfaceMuted,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: TmSpace.xs,
                  runSpacing: 2,
                  children: [
                    Text(
                      _roll.label,
                      style: context.tmText.labelMedium?.copyWith(
                        color: c.inkPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${layout.efficiencyPercent.toStringAsFixed(1)}% fill',
                      style: context.tmText.labelSmall?.copyWith(
                        fontFamily: 'JetBrainsMono',
                        color: c.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: c.canvas,
                  padding: const EdgeInsets.all(TmSpace.md),
                  child: CustomPaint(
                    painter: _NestedRollPainter(
                      layout: layout,
                      navy: c.primary,
                      gold: c.accent,
                      border: c.borderSubtle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (layout.hasOverflow) ...[
              TmBanner(
                tone: TmBannerTone.error,
                title: 'Roll width exceeded',
                message:
                    'Piece(s) ${layout.overflowingPieceIds.join(", ")} exceed '
                    '${_roll.label}. Pick a wider roll (e.g. 36", 44", or 60") or '
                    'enable 90° rotate for straight-grain pieces.',
              ),
              const SizedBox(height: TmSpace.sm),
            ],
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.md),
                child: Row(
                  children: [
                    Expanded(
                      child: _MetricTile(
                        label: 'Est. Main Cloth',
                        value:
                            '${layout.estimatedMainMeters.toStringAsFixed(2)} m',
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: 'Est. Lining',
                        value:
                            '${layout.estimatedLiningMeters.toStringAsFixed(2)} m',
                      ),
                    ),
                    Expanded(
                      child: _MetricTile(
                        label: 'Used Length',
                        value:
                            '${(layout.usedLengthMm / 25.4).toStringAsFixed(1)} in',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TmSpace.sm),
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Roll / Fabric Width',
                      style: context.tmText.labelLarge?.copyWith(
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: TmSpace.xs),
                    Wrap(
                      spacing: TmSpace.xs,
                      runSpacing: TmSpace.xs,
                      children: [
                        for (final r in FabricRollWidth.values)
                          ChoiceChip(
                            label: Text(r.label),
                            selected: _roll == r,
                            onSelected: (_) => setState(() => _roll = r),
                          ),
                      ],
                    ),
                    const Divider(height: TmSpace.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Allow 90° rotate (straight grain)'),
                      subtitle: const Text(
                        '45° bias pieces stay locked on diagonal grain',
                      ),
                      value: _allowRotate,
                      onChanged: (v) => setState(() => _allowRotate = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TmSpace.md),
            TmButton(
              label: 'Print Roll PDF',
              icon: Icons.print_outlined,
              isLoading: _busy,
              fullWidth: true,
              onPressed: _busy ? null : () => _print(doc, layout),
            ),
            const SizedBox(height: TmSpace.xs),
            TmButton(
              label: 'Share for Copy Shop',
              icon: Icons.share_outlined,
              variant: TmButtonVariant.secondary,
              fullWidth: true,
              onPressed: _busy ? null : () => _share(doc, layout),
            ),
            const SizedBox(height: TmSpace.xs),
            OutlinedButton.icon(
              onPressed: _busy ? null : _printRulerTest,
              icon: const Icon(Icons.straighten_rounded, size: 18),
              label: const Text('1-Minute Ruler Test (2"×2" / 5×5 cm)'),
            ),
          ],
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Roll PDF & Yardage')),
          body: split
              ? Padding(
                  padding: const EdgeInsets.all(TmSpace.md),
                  child: Row(
                    children: [
                      Expanded(flex: 6, child: previewCard),
                      const SizedBox(width: TmSpace.md),
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(child: controls),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(TmSpace.md),
                  children: [
                    SizedBox(height: 250, child: previewCard),
                    const SizedBox(height: TmSpace.md),
                    controls,
                  ],
                ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: context.tmText.titleMedium?.copyWith(
              fontFamily: 'JetBrainsMono',
              color: c.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: context.tmText.labelSmall?.copyWith(color: c.inkSecondary),
        ),
      ],
    );
  }
}

class _NestedRollPainter extends CustomPainter {
  const _NestedRollPainter({
    required this.layout,
    required this.navy,
    required this.gold,
    required this.border,
  });

  final NestedLayout layout;
  final Color navy;
  final Color gold;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(
      (size.width - 8) / math.max(1.0, layout.rollWidthMm),
      (size.height - 8) / math.max(1.0, layout.usedLengthMm),
    );
    final w = layout.rollWidthMm * scale;
    final h = layout.usedLengthMm * scale;
    final ox = (size.width - w) * 0.5;
    final oy = (size.height - h) * 0.5;

    final rollRect = Rect.fromLTWH(ox, oy, w, h);
    canvas.drawRect(rollRect, Paint()..color = Colors.white);
    canvas.drawRect(
      rollRect,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final fill = Paint()..color = navy.withValues(alpha: 0.12);
    final stroke = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final wp in layout.toWorldPieces()) {
      final pts = wp.cutContour.flatten(maxErrorMm: 1.5);
      if (pts.length < 3) continue;
      final path = Path()
        ..moveTo(
          ox + pts.first.x * scale,
          oy + (layout.usedLengthMm - pts.first.y) * scale,
        );
      for (final p in pts.skip(1)) {
        path.lineTo(ox + p.x * scale, oy + (layout.usedLengthMm - p.y) * scale);
      }
      path.close();
      canvas.drawPath(path, fill);
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _NestedRollPainter old) => old.layout != layout;
}
