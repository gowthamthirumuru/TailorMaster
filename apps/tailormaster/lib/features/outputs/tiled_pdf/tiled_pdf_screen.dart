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
import 'tiled_pdf_renderer.dart';

/// Output #2 — True-scale tiled A4 / A3 / Letter PDF preview, print & share.
class TiledPdfScreen extends ConsumerStatefulWidget {
  const TiledPdfScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<TiledPdfScreen> createState() => _TiledPdfScreenState();
}

class _TiledPdfScreenState extends ConsumerState<TiledPdfScreen> {
  PdfTilePlanConfig _config = const PdfTilePlanConfig();
  bool _includeCover = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _includeCover = ref.read(appSettingsProvider).includeRulerOnPdf;
  }

  Future<void> _logExportSafely(String action, PdfTilePlan plan) async {
    try {
      await ref
          .read(tailorRepositoryProvider)
          .logExport(
            draftId: widget.draftId,
            format: 'pdf_tiled_${plan.paperSize.name}',
            settings: {
              'action': action,
              'orientation': plan.isLandscape ? 'landscape' : 'portrait',
              'overlapMm': plan.overlapMm,
              'sheets': plan.printedTiles.length,
              'includeCover': _includeCover,
            },
          );
    } catch (_) {
      // Unsaved draft or test stub.
    }
  }

  Future<void> _printPdf(PatternDocument doc, PdfTilePlan plan) async {
    setState(() => _busy = true);
    try {
      final unit = ref.read(appSettingsProvider).displayUnit;
      await Printing.layoutPdf(
        name: '${_safeFileName(doc.title)}_${plan.paperSize.label}.pdf',
        onLayout: (_) => generateTiledPatternPdf(
          document: doc,
          plan: plan,
          unit: unit,
          includeAssemblyCover: _includeCover,
        ),
      );
      await _logExportSafely('print', plan);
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

  Future<void> _sharePdf(PatternDocument doc, PdfTilePlan plan) async {
    setState(() => _busy = true);
    try {
      final shareOrigin = shareOriginFor(context);
      final unit = ref.read(appSettingsProvider).displayUnit;
      final bytes = await generateTiledPatternPdf(
        document: doc,
        plan: plan,
        unit: unit,
        includeAssemblyCover: _includeCover,
      );
      final fileName =
          '${_safeFileName(doc.title)}_${plan.paperSize.label}_100pct.pdf';
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [
            XFile.fromData(bytes, mimeType: 'application/pdf', name: fileName),
          ],
          text:
              '${doc.title} — Print at 100% / Actual Size (${plan.paperSize.label}).',
        ),
      );
      await _logExportSafely('share', plan);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not share PDF: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _printRulerOnly() async {
    setState(() => _busy = true);
    try {
      await Printing.layoutPdf(
        name: 'TailorMaster_Calibration_${_config.paperSize.label}.pdf',
        onLayout: (_) =>
            generateCalibrationRulerPdf(paperSize: _config.paperSize),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open calibration print: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _safeFileName(String raw) => sanitizeExportFilename(raw);

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Tiled A4 / A3 PDF',
      builder: (context, doc, _) {
        final plan = planPdfTiles(doc, config: _config);

        final printedCount = plan.printedTiles.length;
        final totalPages = printedCount + (_includeCover ? 1 : 0);
        final orientLabel = plan.isLandscape ? 'Landscape' : 'Portrait';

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
                  spacing: TmSpace.xs,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      '${plan.paperSize.label} · $orientLabel · ${plan.totalRows}×${plan.totalCols} grid',
                      style: context.tmText.labelMedium?.copyWith(
                        color: c.inkPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$totalPages pages${plan.suppressedBlankCount > 0 ? " (${plan.suppressedBlankCount} blank skipped)" : ""}',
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
                    painter: _TileMapPainter(
                      document: doc,
                      plan: plan,
                      navy: c.primary,
                      gold: c.accent,
                      muted: c.inkMuted,
                      border: c.borderSubtle,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        final controlsColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const TmBanner(
              tone: TmBannerTone.warning,
              title: 'Print at 100% / Actual Size',
              message:
                  'Disable "Fit to Page" or "Scale to Fit". Measure the 2" × 2" and 5 × 5 cm calibration squares on Page 1 with a steel ruler (±0.5 mm).',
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
                      'Paper Size',
                      style: context.tmText.labelLarge?.copyWith(
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: TmSpace.xs),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<PdfPaperSize>(
                        segments: [
                          for (final s in PdfPaperSize.values)
                            ButtonSegment(value: s, label: Text(s.label)),
                        ],
                        selected: {_config.paperSize},
                        onSelectionChanged: (sel) => setState(
                          () =>
                              _config = _config.copyWith(paperSize: sel.first),
                        ),
                      ),
                    ),
                    const SizedBox(height: TmSpace.sm),
                    Text(
                      'Orientation',
                      style: context.tmText.labelLarge?.copyWith(
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: TmSpace.xs),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<PdfOrientation>(
                        segments: const [
                          ButtonSegment(
                            value: PdfOrientation.auto,
                            label: Text('Auto'),
                          ),
                          ButtonSegment(
                            value: PdfOrientation.portrait,
                            label: Text('Port.'),
                          ),
                          ButtonSegment(
                            value: PdfOrientation.landscape,
                            label: Text('Land.'),
                          ),
                        ],
                        selected: {_config.orientation},
                        onSelectionChanged: (sel) => setState(
                          () => _config = _config.copyWith(
                            orientation: sel.first,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: TmSpace.sm),
                    Text(
                      'Tape Overlap Margin',
                      style: context.tmText.labelLarge?.copyWith(
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: TmSpace.xs),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<double>(
                        segments: const [
                          ButtonSegment(value: 0, label: Text('0 mm')),
                          ButtonSegment(value: 10, label: Text('10 mm')),
                          ButtonSegment(value: 15, label: Text('15 mm')),
                        ],
                        selected: {_config.overlapMm},
                        onSelectionChanged: (sel) => setState(
                          () =>
                              _config = _config.copyWith(overlapMm: sel.first),
                        ),
                      ),
                    ),
                    const Divider(height: TmSpace.lg),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Skip blank tiles'),
                      subtitle: Text(
                        plan.suppressedBlankCount > 0
                            ? 'Saves ${plan.suppressedBlankCount} empty sheet(s)'
                            : 'No blank tiles in current grid',
                      ),
                      value: _config.suppressBlankTiles,
                      onChanged: (v) => setState(
                        () => _config = _config.copyWith(suppressBlankTiles: v),
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Include Page 1 ruler & map'),
                      subtitle: const Text('Recommended for 100% scale check'),
                      value: _includeCover,
                      onChanged: (v) => setState(() => _includeCover = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TmSpace.md),
            TmButton(
              label: 'Print PDF ($totalPages pages)',
              icon: Icons.print_outlined,
              isLoading: _busy,
              fullWidth: true,
              onPressed: _busy ? null : () => _printPdf(doc, plan),
            ),
            const SizedBox(height: TmSpace.xs),
            TmButton(
              label: 'Share / Save PDF',
              icon: Icons.share_outlined,
              variant: TmButtonVariant.secondary,
              fullWidth: true,
              onPressed: _busy ? null : () => _sharePdf(doc, plan),
            ),
            const SizedBox(height: TmSpace.xs),
            TextButton.icon(
              onPressed: _busy ? null : _printRulerOnly,
              icon: const Icon(Icons.straighten_rounded, size: 18),
              label: const Text('Print Calibration Ruler Only'),
            ),
          ],
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Tiled A4 / A3 PDF')),
          body: split
              ? Padding(
                  padding: const EdgeInsets.all(TmSpace.md),
                  child: Row(
                    children: [
                      Expanded(flex: 6, child: previewCard),
                      const SizedBox(width: TmSpace.md),
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(child: controlsColumn),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(TmSpace.md),
                  children: [
                    SizedBox(height: 240, child: previewCard),
                    const SizedBox(height: TmSpace.md),
                    controlsColumn,
                  ],
                ),
        );
      },
    );
  }
}

class _TileMapPainter extends CustomPainter {
  const _TileMapPainter({
    required this.document,
    required this.plan,
    required this.navy,
    required this.gold,
    required this.muted,
    required this.border,
  });

  final PatternDocument document;
  final PdfTilePlan plan;
  final Color navy;
  final Color gold;
  final Color muted;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final minX = plan.allTiles.first.worldBounds.minX;
    final maxX = plan.allTiles.last.worldBounds.maxX;
    final maxY = plan.allTiles.first.worldBounds.maxY;
    final minY = plan.allTiles.last.worldBounds.minY;
    final gridW = math.max(1.0, maxX - minX);
    final gridH = math.max(1.0, maxY - minY);

    final scale = math.min((size.width - 8) / gridW, (size.height - 8) / gridH);
    final ox = (size.width - gridW * scale) * 0.5;
    final oy = (size.height - gridH * scale) * 0.5;

    // Flip Y for screen coordinates (world +Y is up, screen +Y is down).
    double tx(double wx) => ox + (wx - minX) * scale;
    double ty(double wy) => oy + (maxY - wy) * scale;

    // 1. Tile background fills
    for (final tile in plan.allTiles) {
      final r = Rect.fromLTRB(
        tx(tile.trimBounds.minX),
        ty(tile.trimBounds.maxY),
        tx(tile.trimBounds.maxX),
        ty(tile.trimBounds.minY),
      );
      final fill = Paint()
        ..color = tile.shouldPrint
            ? Colors.white
            : border.withValues(alpha: 0.25);
      canvas.drawRect(r, fill);
    }

    // 2. Pattern piece silhouettes
    final pieceFill = Paint()..color = navy.withValues(alpha: 0.12);
    final pieceStroke = Paint()
      ..color = navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final piece in document.pieces) {
      final pts = piece.cutContour.flatten(maxErrorMm: 1.5);
      if (pts.length < 3) continue;
      final path = Path()..moveTo(tx(pts.first.x), ty(pts.first.y));
      for (final p in pts.skip(1)) {
        path.lineTo(tx(p.x), ty(p.y));
      }
      path.close();
      canvas.drawPath(path, pieceFill);
      canvas.drawPath(path, pieceStroke);
    }

    // 3. Tile borders & labels
    for (final tile in plan.allTiles) {
      final r = Rect.fromLTRB(
        tx(tile.trimBounds.minX),
        ty(tile.trimBounds.maxY),
        tx(tile.trimBounds.maxX),
        ty(tile.trimBounds.minY),
      );
      final stroke = Paint()
        ..color = tile.shouldPrint ? gold : border
        ..style = PaintingStyle.stroke
        ..strokeWidth = tile.shouldPrint ? 1.5 : 0.9;
      canvas.drawRect(r, stroke);

      final label = tile.shouldPrint ? '${tile.printIndex}' : 'skip';
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontSize: tile.shouldPrint ? 11 : 9,
            fontWeight: tile.shouldPrint ? FontWeight.w700 : FontWeight.w500,
            color: tile.shouldPrint ? navy : muted,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      if (r.width >= tp.width + 4 && r.height >= tp.height + 4) {
        tp.paint(canvas, Offset(r.left + 4, r.top + 3));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TileMapPainter old) =>
      old.document != document || old.plan != plan || old.navy != navy;
}
