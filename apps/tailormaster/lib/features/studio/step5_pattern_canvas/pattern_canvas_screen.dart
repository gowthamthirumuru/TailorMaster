import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../state/studio_session_provider.dart';
import 'customization_panel.dart';
import 'pattern_painter.dart';
import 'ruler_bars.dart';

/// Studio Step 5 — Hero interactive zoomable CAD Pattern Canvas.
/// - Compact phone: full-screen canvas + draggable Customization bottom sheet
/// - Tablet (`>= 840dp`): side-by-side Customization panel + CAD Canvas
class PatternCanvasScreen extends ConsumerStatefulWidget {
  const PatternCanvasScreen({super.key});

  @override
  ConsumerState<PatternCanvasScreen> createState() =>
      _PatternCanvasScreenState();
}

class _PatternCanvasScreenState extends ConsumerState<PatternCanvasScreen> {
  final TransformationController _tx = TransformationController();
  PatternLayerVisibility _layers = const PatternLayerVisibility();
  String? _selectedPieceId;
  bool _isFullscreen = false;
  double _zoom = 1.0;
  double _panX = 0.0;
  double _panY = 0.0;

  @override
  void initState() {
    super.initState();
    _tx.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final s = _tx.value.getMaxScaleOnAxis();
    final t = _tx.value.getTranslation();
    if ((s - _zoom).abs() > 0.001 ||
        (t.x - _panX).abs() > 0.5 ||
        (t.y - _panY).abs() > 0.5) {
      setState(() {
        _zoom = s;
        _panX = t.x;
        _panY = t.y;
      });
    }
  }

  @override
  void dispose() {
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _tx
      ..removeListener(_onTransformChanged)
      ..dispose();
    super.dispose();
  }

  void _toggleFullscreen() {
    final next = !_isFullscreen;
    setState(() {
      _isFullscreen = next;
      _tx.value = Matrix4.identity();
    });
    SystemChrome.setEnabledSystemUIMode(
      next ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  void _fitView() {
    _tx.value = Matrix4.identity();
  }

  void _showLayersSheet() {
    showTmBottomSheet<void>(
      context: context,
      title: 'Pattern Layers',
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          void toggle(PatternLayerVisibility next) {
            setState(() => _layers = next);
            setModalState(() {});
          }

          return ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(TmSpace.sm),
            children: [
              SwitchListTile(
                title: const Text('Cut Outline (ASTM 1)'),
                value: _layers.showCut,
                onChanged: (v) => toggle(_layers.copyWith(showCut: v)),
              ),
              SwitchListTile(
                title: const Text('Stitch Line (ASTM 14)'),
                value: _layers.showStitch,
                onChanged: (v) => toggle(_layers.copyWith(showStitch: v)),
              ),
              SwitchListTile(
                title: const Text('Fold Edges'),
                value: _layers.showFold,
                onChanged: (v) => toggle(_layers.copyWith(showFold: v)),
              ),
              SwitchListTile(
                title: const Text('Piece Labels'),
                value: _layers.showLabels,
                onChanged: (v) => toggle(_layers.copyWith(showLabels: v)),
              ),
              SwitchListTile(
                title: const Text('Seam Allowance Shading'),
                value: _layers.showSeamShade,
                onChanged: (v) => toggle(_layers.copyWith(showSeamShade: v)),
              ),
              SwitchListTile(
                title: const Text('Darts & Bust Apex (ASTM 8 / 13)'),
                value: _layers.showDarts,
                onChanged: (v) => toggle(_layers.copyWith(showDarts: v)),
              ),
              SwitchListTile(
                title: const Text('Notches (ASTM 4)'),
                value: _layers.showNotches,
                onChanged: (v) => toggle(_layers.copyWith(showNotches: v)),
              ),
              SwitchListTile(
                title: const Text('Grainline / 45° Bias (ASTM 7)'),
                value: _layers.showGrain,
                onChanged: (v) => toggle(_layers.copyWith(showGrain: v)),
              ),
              SwitchListTile(
                title: const Text('Construction Grid'),
                value: _layers.showGrid,
                onChanged: (v) => toggle(_layers.copyWith(showGrid: v)),
              ),
              SwitchListTile(
                title: const Text('Dimensions & Callouts'),
                value: _layers.showDimensions,
                onChanged: (v) => toggle(_layers.copyWith(showDimensions: v)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleCanvasTap(
    TapUpDetails details,
    Size canvasSize,
    PatternDocument doc,
  ) {
    if (doc.pieces.isEmpty || canvasSize.width <= 0 || canvasSize.height <= 0) {
      return;
    }
    final painter = PatternPainter(
      document: doc,
      unit: ref.read(appSettingsProvider).displayUnit,
    );
    final vp = painter.computeViewport(canvasSize);
    final scenePt = _tx.toScene(details.localPosition);
    final worldPt = Vec2(
      (scenePt.dx - vp.originX) / vp.scale,
      (vp.originY - scenePt.dy) / vp.scale,
    );

    String? hit;
    for (final p in doc.pieces) {
      if (p.boundingBox().containsPoint(worldPt)) {
        hit = p.id;
        break;
      }
    }
    setState(() => _selectedPieceId = hit);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final notifier = ref.read(studioSessionProvider.notifier);
    final doc = ref.watch(computedPatternProvider);
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    final armholeMm = doc.computedMetricsMm['totalArmholeArc'] ?? 0;
    final capMm = doc.computedMetricsMm['sleeveCapArc'] ?? 0;
    final easeMm = doc.computedMetricsMm['sleeveCapEase'] ?? 0;
    final selectedPiece = _selectedPieceId == null
        ? null
        : doc.pieceById(_selectedPieceId!);

    final canvasArea = Column(
      children: [
        if (!_isFullscreen)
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
                  child: TmFitBadge(
                    status: doc.hasErrors
                        ? TmFitStatus.mismatch
                        : (doc.hasWarnings
                              ? TmFitStatus.warning
                              : TmFitStatus.optimal),
                    label:
                        'Armhole ${formatWithDisplayFormat(armholeMm, ref.read(appSettingsProvider).displayFormat, fractionDigits: 1)} ↔ '
                        'Cap ${formatWithDisplayFormat(capMm, ref.read(appSettingsProvider).displayFormat, fractionDigits: 1)} '
                        '(+${formatWithDisplayFormat(easeMm, ref.read(appSettingsProvider).displayFormat, fractionDigits: 2)})',
                  ),
                ),
                const SizedBox(width: TmSpace.xs),
                IconButton(
                  tooltip: 'Fit View',
                  onPressed: _fitView,
                  icon: const Icon(Icons.fit_screen_outlined, size: 20),
                ),
                IconButton(
                  tooltip: 'Full Screen',
                  onPressed: _toggleFullscreen,
                  icon: const Icon(Icons.fullscreen_rounded, size: 22),
                ),
              ],
            ),
          ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final canvasSize = Size(
                (constraints.maxWidth - 28).clamp(1.0, double.infinity),
                (constraints.maxHeight - 24).clamp(1.0, double.infinity),
              );
              final painter = PatternPainter(
                document: doc,
                unit: unit,
                useFractions:
                    ref.watch(appSettingsProvider).displayFormat.useFractions,
                layers: _layers,
                selectedPieceId: _selectedPieceId,
                accentColor: c.accent,
              );
              final vp = painter.computeViewport(canvasSize);
              final txScale = _tx.value.getMaxScaleOnAxis();
              final txX = _tx.value.getTranslation().x;
              final txY = _tx.value.getTranslation().y;

              return Stack(
                children: [
                  Column(
                    children: [
                      // Top horizontal ruler corner + bar
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 24,
                            color: c.surfaceMuted,
                            alignment: Alignment.center,
                            child: Text(
                              unit == DisplayUnit.inches ? 'in' : 'cm',
                              style: context.tmText.labelSmall,
                            ),
                          ),
                          Expanded(
                            child: RulerBar(
                              axis: Axis.horizontal,
                              unit: unit,
                              pixelsPerMm: vp.scale * txScale,
                              originOffsetPx: vp.originX * txScale + txX,
                              worldLengthMm: vp.box.width,
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            RulerBar(
                              axis: Axis.vertical,
                              unit: unit,
                              pixelsPerMm: vp.scale * txScale,
                              originOffsetPx: vp.originY * txScale + txY,
                              worldLengthMm: vp.box.height,
                            ),
                            Expanded(
                              child: GestureDetector(
                                onDoubleTap: _fitView,
                                onTapUp: (d) =>
                                    _handleCanvasTap(d, canvasSize, doc),
                                child: InteractiveViewer(
                                  transformationController: _tx,
                                  minScale: 0.25,
                                  maxScale: 8.0,
                                  boundaryMargin: const EdgeInsets.all(200),
                                  child: CustomPaint(
                                    size: canvasSize,
                                    painter: painter,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (_isFullscreen)
                    Positioned(
                      right: 12,
                      top: 32,
                      child: Material(
                        color: c.surface.withValues(alpha: 0.92),
                        elevation: 3,
                        borderRadius: TmRadius.pillAll,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Fit View',
                              visualDensity: VisualDensity.compact,
                              onPressed: _fitView,
                              icon: const Icon(
                                Icons.fit_screen_outlined,
                                size: 20,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Layers',
                              visualDensity: VisualDensity.compact,
                              onPressed: _showLayersSheet,
                              icon: const Icon(Icons.layers_outlined, size: 20),
                            ),
                            IconButton(
                              tooltip: 'Exit Full Screen',
                              visualDensity: VisualDensity.compact,
                              onPressed: _toggleFullscreen,
                              icon: const Icon(
                                Icons.fullscreen_exit_rounded,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (selectedPiece != null)
                    Positioned(
                      left: 36,
                      right: _isFullscreen ? 148 : 12,
                      top: 32,
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: TmSpace.sm,
                            vertical: TmSpace.xs,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${selectedPiece.name} · '
                                  '${formatWithDisplayFormat(selectedPiece.boundingBox().width, ref.read(appSettingsProvider).displayFormat, fractionDigits: 1)} × '
                                  '${formatWithDisplayFormat(selectedPiece.boundingBox().height, ref.read(appSettingsProvider).displayFormat, fractionDigits: 1)} · '
                                  '${selectedPiece.cutInstruction}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.tmText.labelMedium?.copyWith(
                                    color: c.inkPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(Icons.close, size: 16),
                                onPressed: () =>
                                    setState(() => _selectedPieceId = null),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        // Action strip — Output #1 Marking Guide & Output Hub
        if (!_isFullscreen)
          Container(
            padding: const EdgeInsets.fromLTRB(TmSpace.sm, 6, TmSpace.sm, 4),
            color: c.surface,
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () =>
                        context.push('/outputs/${session.draftId}/guide'),
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: const Text(
                      'Marking Guide',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: TmSpace.xs),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onPressed: () =>
                        context.push('/outputs/${session.draftId}'),
                    icon: const Icon(Icons.output_rounded, size: 18),
                    label: const Text(
                      'Export / Cut',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        // Legend strip
        if (!_isFullscreen)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TmSpace.md,
              vertical: 6,
            ),
            color: c.surfaceMuted,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                _LegendDot(color: TmCadColors.cutLine, label: 'Cut'),
                SizedBox(width: TmSpace.sm),
                _LegendDot(color: TmCadColors.stitchLine, label: 'Stitch'),
                SizedBox(width: TmSpace.sm),
                _LegendDot(color: TmCadColors.foldLine, label: 'Fold'),
                SizedBox(width: TmSpace.sm),
                _LegendDot(color: TmCadColors.dartLine, label: 'Dart'),
              ],
            ),
          ),
      ],
    );

    return PopScope(
      canPop: !_isFullscreen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isFullscreen) _toggleFullscreen();
      },
      child: Scaffold(
        appBar: _isFullscreen
            ? null
            : AppBar(
                title: Text(
                  session.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                actions: [
                  IconButton(
                    tooltip: 'Undo',
                    onPressed: session.canUndo ? notifier.undo : null,
                    icon: const Icon(Icons.undo),
                  ),
                  IconButton(
                    tooltip: 'Redo',
                    onPressed: session.canRedo ? notifier.redo : null,
                    icon: const Icon(Icons.redo),
                  ),
                  IconButton(
                    tooltip: 'Layers',
                    onPressed: _showLayersSheet,
                    icon: const Icon(Icons.layers_outlined),
                  ),
                  IconButton(
                    tooltip: 'Save Draft',
                    onPressed: () async {
                      await notifier.saveDraft();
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
        body: _isFullscreen
            ? SafeArea(child: canvasArea)
            : (split
                  ? Row(
                      children: [
                        SizedBox(
                          width: context.sizeClass.isLargeDesktop ? 400 : 360,
                          child: const CustomizationPanel(),
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(child: canvasArea),
                      ],
                    )
                  : Stack(
                      children: [
                        Positioned.fill(bottom: 112, child: canvasArea),
                        DraggableScrollableSheet(
                          initialChildSize: 0.16,
                          minChildSize: 0.16,
                          maxChildSize: 0.72,
                          snap: true,
                          builder: (ctx, scrollCtrl) => Container(
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: TmRadius.sheetTop,
                              boxShadow: TmElevation.modal,
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: TmSpace.xs),
                                Container(
                                  width: 36,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: c.borderSubtle,
                                    borderRadius: TmRadius.pillAll,
                                  ),
                                ),
                                Expanded(
                                  child: CustomizationPanel(
                                    scrollController: scrollCtrl,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 3, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.tmText.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
