import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/projector_palettes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/database_providers.dart';
import '../../studio/step5_pattern_canvas/pattern_painter.dart';
import '../output_draft_gate.dart';

/// Output #4 — Full-screen high-contrast overhead Projector Cutting Mode with
/// 4-corner `Homography3x3` keystone calibration, exact world-space `2"×2"` &
/// `5×5 cm` calibration squares, `±1 px` D-pad nudgers, mirror/rotate/scale-lock,
/// and 3 cloth-contrast palettes.
class ProjectorScreen extends ConsumerStatefulWidget {
  const ProjectorScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<ProjectorScreen> createState() => _ProjectorScreenState();
}

class _ProjectorScreenState extends ConsumerState<ProjectorScreen> {
  static const double _kHandleInset = 24.0;

  ProjectorPaletteId _palette = ProjectorPaletteId.dark;
  bool _calibrating = false;
  bool _mirrorH = false;
  bool _scaleLocked = false;
  int _quarterTurns = 0;
  double _manualScale = 1.0;
  int _activeCorner = 0;
  String? _calibrationError;

  // Normalized destination offsets (fraction of viewport width/height) so
  // keystone calibration survives screen resizes & orientation changes.
  List<Offset> _dstNormOffsets = const [
    Offset.zero,
    Offset.zero,
    Offset.zero,
    Offset.zero,
  ];
  Size _lastSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _setWakelock(true);
    _loadSavedCalibration();
  }

  @override
  void dispose() {
    _setWakelock(false);
    super.dispose();
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (e) {
      debugPrint('TailorMaster: wakelock toggle($enable) failed: $e');
    }
  }

  Future<void> _loadSavedCalibration() async {
    try {
      final saved = await ref
          .read(tailorRepositoryProvider)
          .getLatestProjectorCalibration();
      if (saved == null || !mounted) return;
      final raw = jsonDecode(saved.cornersJson);
      if (raw is List && raw.length == 4) {
        final loaded = <Offset>[];
        for (final entry in raw) {
          if (entry is Map && entry['x'] is num && entry['y'] is num) {
            loaded.add(
              Offset(
                (entry['x'] as num).toDouble().clamp(-0.45, 0.45),
                (entry['y'] as num).toDouble().clamp(-0.45, 0.45),
              ),
            );
          }
        }
        if (loaded.length == 4) {
          setState(() {
            _dstNormOffsets = loaded;
            _palette = ProjectorPaletteId.values.firstWhere(
              (p) => p.name == saved.palette,
              orElse: () => _palette,
            );
          });
        }
      }
    } catch (e) {
      debugPrint('TailorMaster: could not load projector calibration: $e');
    }
  }

  Future<void> _persistCalibration() async {
    try {
      final cornersJson = jsonEncode([
        for (final o in _dstNormOffsets) {'x': o.dx, 'y': o.dy},
      ]);
      await ref
          .read(tailorRepositoryProvider)
          .saveProjectorCalibration(
            refWidthMm: 50.8,
            refHeightMm: 50.8,
            cornersJson: cornersJson,
            palette: _palette.name,
          );
    } catch (e) {
      debugPrint('TailorMaster: could not persist projector calibration: $e');
    }
  }

  List<Offset> _baseCorners(Size size) {
    final insetX = math.min(_kHandleInset, size.width * 0.25);
    final insetY = math.min(_kHandleInset, size.height * 0.25);
    return [
      Offset(insetX, insetY),
      Offset(size.width - insetX, insetY),
      Offset(size.width - insetX, size.height - insetY),
      Offset(insetX, size.height - insetY),
    ];
  }

  Offset _clampedHandlePos(int index, Size size) {
    final base = _baseCorners(size)[index];
    final raw = Offset(
      base.dx + _dstNormOffsets[index].dx * size.width,
      base.dy + _dstNormOffsets[index].dy * size.height,
    );
    return Offset(
      raw.dx.clamp(22.0, math.max(22.0, size.width - 22.0)),
      raw.dy.clamp(22.0, math.max(22.0, size.height - 22.0)),
    );
  }

  void _updateCornerByDelta(int index, Offset delta, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final base = _baseCorners(size)[index];
    final current = _clampedHandlePos(index, size);
    final next = Offset(
      (current.dx + delta.dx).clamp(22.0, math.max(22.0, size.width - 22.0)),
      (current.dy + delta.dy).clamp(22.0, math.max(22.0, size.height - 22.0)),
    );
    final copy = [..._dstNormOffsets];
    copy[index] = Offset(
      (next.dx - base.dx) / size.width,
      (next.dy - base.dy) / size.height,
    );
    setState(() => _dstNormOffsets = copy);
    _persistCalibration();
  }

  void _resetCalibration() {
    setState(() {
      _dstNormOffsets = const [
        Offset.zero,
        Offset.zero,
        Offset.zero,
        Offset.zero,
      ];
      _mirrorH = false;
      _quarterTurns = 0;
      _manualScale = 1.0;
      _calibrationError = null;
    });
    _persistCalibration();
  }

  ({Matrix4 matrix, bool degenerate}) _computeHomography(Size size) {
    if (size.width <= 1 || size.height <= 1) {
      return (matrix: Matrix4.identity(), degenerate: false);
    }
    // `src` matches the EXACT draggable handle base positions (zero 24px offset!).
    final base = _baseCorners(size);
    final src = [for (final pt in base) Vec2(pt.dx, pt.dy)];
    final dst = [
      for (var i = 0; i < 4; i++)
        () {
          final p = _clampedHandlePos(i, size);
          return Vec2(p.dx, p.dy);
        }(),
    ];
    try {
      final h = Homography3x3.fromFourPoints(src, dst);
      return (
        matrix: Matrix4.fromList(h.toColumnMajor4x4()),
        degenerate: false,
      );
    } catch (_) {
      return (matrix: Matrix4.identity(), degenerate: true);
    }
  }

  void _showHelpSheet() {
    showTmBottomSheet<void>(
      context: context,
      title: 'Projector Setup & Latency Tips',
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(TmSpace.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            TmBanner(
              tone: TmBannerTone.info,
              title: 'Best Accuracy: Wired Connection',
              message:
                  'Use a USB-C to HDMI adapter for zero lag and crisp edges. Wireless Miracast/Cast may compress thin lines or add slight latency.',
            ),
            SizedBox(height: TmSpace.sm),
            Text(
              '1. Hang projector strictly perpendicular above your cutting mat.\n'
              '2. Tap "Calibrate" and drag the 4 corner circles (or nudge ±1 px) until the projected outer frame sits square with your mat.\n'
              '3. Adjust Scale (%) until the projected 2" × 2" and 5 × 5 cm calibration squares match a physical steel ruler (±0.5 mm).\n'
              '4. Tap "Lock" before cutting so accidental touches cannot shift the pattern!',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final p = _palette;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Projector Mode',
      builder: (context, doc, _) => Scaffold(
        backgroundColor: p.background,
        appBar: AppBar(
          backgroundColor: p.background.withValues(alpha: 0.92),
          foregroundColor: p.cutLine,
          elevation: 0,
          title: const Text('Projector Mode'),
          actions: [
            IconButton(
              tooltip: _scaleLocked ? 'Unlock Scale' : 'Lock Scale',
              onPressed: () => setState(() => _scaleLocked = !_scaleLocked),
              icon: Icon(
                _scaleLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
              ),
            ),
            IconButton(
              tooltip: 'Setup Help',
              onPressed: _showHelpSheet,
              icon: const Icon(Icons.help_outline_rounded),
            ),
          ],
        ),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            _lastSize = size;
            final homography = _computeHomography(size);
            if (homography.degenerate && _calibrationError == null) {
              _calibrationError =
                  'Corner quad is collapsed — reset or separate corners.';
            } else if (!homography.degenerate && _calibrationError != null) {
              _calibrationError = null;
            }

            final baseCorners = _baseCorners(size);
            final patternPainter = PatternPainter(
              document: doc,
              unit: unit,
              mode: PatternRenderMode.projector,
              projectorPalette: _palette,
              layers: PatternLayerVisibility(
                showGrid: _calibrating,
                showSeamShade: false,
                showDimensions: !_calibrating,
              ),
            );
            final pxPerMm = patternPainter.computeViewport(size).scale;

            return Stack(
              children: [
                // Warped, scaled, mirrored & rotated true-scale pattern + calibration square
                // (NO RotatedBox constraint swap — pure centered Matrix4 rotation!)
                Positioned.fill(
                  child: Transform(
                    alignment: Alignment.topLeft,
                    transform: homography.matrix,
                    child: Transform.scale(
                      alignment: Alignment.center,
                      scaleX: _mirrorH ? -_manualScale : _manualScale,
                      scaleY: _manualScale,
                      child: Transform.rotate(
                        alignment: Alignment.center,
                        angle: _quarterTurns * (math.pi / 2.0),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(size: size, painter: patternPainter),
                            CustomPaint(
                              size: size,
                              painter: _CalibrationOverlayPainter(
                                pxPerMm: pxPerMm,
                                baseCorners: baseCorners,
                                showFrame: _calibrating,
                                palette: _palette,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_calibrationError != null)
                  Positioned(
                    top: 8,
                    left: 12,
                    right: 12,
                    child: TmBanner(
                      tone: TmBannerTone.warning,
                      message: _calibrationError!,
                    ),
                  ),
                // Draggable 4-corner handles anchored directly at homography corners
                if (_calibrating)
                  for (var i = 0; i < 4; i++)
                    () {
                      final pos = _clampedHandlePos(i, size);
                      return Positioned(
                        left: pos.dx - 22,
                        top: pos.dy - 22,
                        child: GestureDetector(
                          onTap: () => setState(() => _activeCorner = i),
                          onPanUpdate: (d) {
                            _activeCorner = i;
                            _updateCornerByDelta(i, d.delta, size);
                          },
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _activeCorner == i
                                  ? p.stitchLine.withValues(alpha: 0.35)
                                  : p.cutLine.withValues(alpha: 0.2),
                              border: Border.all(
                                color: _activeCorner == i
                                    ? p.stitchLine
                                    : p.cutLine,
                                width: 2.5,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              const ['TL', 'TR', 'BR', 'BL'][i],
                              style: TextStyle(
                                color: p.cutLine,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      );
                    }(),
                // ±1px D-pad nudger when calibrating
                if (_calibrating)
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: p.background.withValues(alpha: 0.85),
                        borderRadius: TmRadius.cardAll,
                        border: Border.all(color: p.gridAndText),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            color: p.cutLine,
                            onPressed: () => _updateCornerByDelta(
                              _activeCorner,
                              const Offset(0, -1),
                              size,
                            ),
                            icon: const Icon(Icons.keyboard_arrow_up),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                color: p.cutLine,
                                onPressed: () => _updateCornerByDelta(
                                  _activeCorner,
                                  const Offset(-1, 0),
                                  size,
                                ),
                                icon: const Icon(Icons.keyboard_arrow_left),
                              ),
                              Text(
                                const ['TL', 'TR', 'BR', 'BL'][_activeCorner],
                                style: TextStyle(
                                  color: p.stitchLine,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                color: p.cutLine,
                                onPressed: () => _updateCornerByDelta(
                                  _activeCorner,
                                  const Offset(1, 0),
                                  size,
                                ),
                                icon: const Icon(Icons.keyboard_arrow_right),
                              ),
                            ],
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            color: p.cutLine,
                            onPressed: () => _updateCornerByDelta(
                              _activeCorner,
                              const Offset(0, 1),
                              size,
                            ),
                            icon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: TmSpace.sm,
              vertical: TmSpace.xs,
            ),
            decoration: BoxDecoration(
              color: p.background.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(color: p.gridAndText.withValues(alpha: 0.4)),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('Calibrate'),
                    selected: _calibrating,
                    onSelected: _scaleLocked
                        ? null
                        : (v) => setState(() => _calibrating = v),
                  ),
                  const SizedBox(width: 6),
                  for (final pal in ProjectorPaletteId.values) ...[
                    ChoiceChip(
                      label: Text(switch (pal) {
                        ProjectorPaletteId.dark => 'Dark',
                        ProjectorPaletteId.light => 'Light',
                        ProjectorPaletteId.neonGreen => 'Neon',
                      }),
                      selected: _palette == pal,
                      onSelected: (_) => setState(() => _palette = pal),
                    ),
                    const SizedBox(width: 6),
                  ],
                  IconButton(
                    tooltip: 'Mirror Horizontal',
                    color: _mirrorH ? p.stitchLine : p.cutLine,
                    onPressed: _scaleLocked
                        ? null
                        : () => setState(() => _mirrorH = !_mirrorH),
                    icon: const Icon(Icons.flip_rounded),
                  ),
                  IconButton(
                    tooltip: 'Rotate 90°',
                    color: p.cutLine,
                    onPressed: _scaleLocked
                        ? null
                        : () => setState(
                            () => _quarterTurns = (_quarterTurns + 1) % 4,
                          ),
                    icon: const Icon(Icons.rotate_right_rounded),
                  ),
                  IconButton(
                    tooltip: 'Scale Down',
                    color: p.cutLine,
                    onPressed: _scaleLocked
                        ? null
                        : () => setState(
                            () => _manualScale = (_manualScale - 0.05).clamp(
                              0.5,
                              2.0,
                            ),
                          ),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '${(_manualScale * 100).round()}%',
                    style: TextStyle(
                      color: p.cutLine,
                      fontFamily: 'JetBrainsMono',
                      fontSize: 12,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Scale Up',
                    color: p.cutLine,
                    onPressed: _scaleLocked
                        ? null
                        : () => setState(
                            () => _manualScale = (_manualScale + 0.05).clamp(
                              0.5,
                              2.0,
                            ),
                          ),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  IconButton(
                    tooltip: 'Reset Calibration',
                    color: p.cutLine,
                    onPressed: !_scaleLocked && _lastSize.width > 0
                        ? _resetCalibration
                        : null,
                    icon: const Icon(Icons.restart_alt_rounded),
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

/// Draws exact world-space `2"×2"` (`50.8 mm`) and `5×5 cm` (`50.0 mm`) steel-ruler
/// reference squares plus the calibration frame strictly inside the warped frame.
class _CalibrationOverlayPainter extends CustomPainter {
  const _CalibrationOverlayPainter({
    required this.pxPerMm,
    required this.baseCorners,
    required this.showFrame,
    required this.palette,
  });

  final double pxPerMm;
  final List<Offset> baseCorners;
  final bool showFrame;
  final ProjectorPaletteId palette;

  @override
  void paint(Canvas canvas, Size size) {
    if (showFrame && baseCorners.length == 4) {
      final framePath = Path()
        ..moveTo(baseCorners[0].dx, baseCorners[0].dy)
        ..lineTo(baseCorners[1].dx, baseCorners[1].dy)
        ..lineTo(baseCorners[2].dx, baseCorners[2].dy)
        ..lineTo(baseCorners[3].dx, baseCorners[3].dy)
        ..close();
      canvas.drawPath(
        framePath,
        Paint()
          ..color = palette.stitchLine.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Draw exact world-space 2" × 2" (50.8 mm) and 5 × 5 cm (50.0 mm) squares
    // whenever calibrating (or when scale check is meaningful).
    if (!showFrame || pxPerMm <= 0) return;

    final twoInPx = 50.8 * pxPerMm;
    final fiveCmPx = 50.0 * pxPerMm;
    const originX = 36.0;
    const originY = 36.0;

    void drawSquare(double sidePx, Color color, String label, double left) {
      final rect = Rect.fromLTWH(left, originY, sidePx, sidePx);
      canvas.drawRect(
        rect,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            fontFamily: 'JetBrainsMono',
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(left + 4, originY + sidePx + 3));
    }

    drawSquare(twoInPx, palette.dartLine, '2" × 2" (50.8 mm)', originX);
    drawSquare(
      fiveCmPx,
      palette.stitchLine,
      '5 × 5 cm (50 mm)',
      originX + twoInPx + 14,
    );
  }

  @override
  bool shouldRepaint(covariant _CalibrationOverlayPainter old) =>
      old.pxPerMm != pxPerMm ||
      old.showFrame != showFrame ||
      old.palette != palette ||
      old.baseCorners != baseCorners;
}
