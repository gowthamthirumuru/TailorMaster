import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/projector_palettes.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../studio/state/studio_session_provider.dart';
import '../../studio/step5_pattern_canvas/pattern_painter.dart';

/// Output #4 — Full-screen high-contrast overhead Projector Cutting Mode with
/// 4-corner `Homography3x3` keystone calibration, `±1 px` D-pad nudgers,
/// mirror/rotate/scale-lock controls, and 3 cloth-contrast palettes.
class ProjectorScreen extends ConsumerStatefulWidget {
  const ProjectorScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<ProjectorScreen> createState() => _ProjectorScreenState();
}

class _ProjectorScreenState extends ConsumerState<ProjectorScreen> {
  ProjectorPaletteId _palette = ProjectorPaletteId.dark;
  bool _calibrating = false;
  bool _mirrorH = false;
  bool _scaleLocked = false;
  int _quarterTurns = 0;
  double _manualScale = 1.0;
  int _activeCorner = 0;

  // Normalized destination corners (TL, TR, BR, BL) inside the viewport.
  List<Offset> _dstOffsets = const [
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
  }

  @override
  void dispose() {
    _setWakelock(false);
    super.dispose();
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (_) {}
  }

  void _resetCalibration() {
    setState(() {
      _dstOffsets = const [Offset.zero, Offset.zero, Offset.zero, Offset.zero];
      _mirrorH = false;
      _quarterTurns = 0;
      _manualScale = 1.0;
    });
  }

  void _nudgeActiveCorner(double dx, double dy) {
    setState(() {
      final copy = [..._dstOffsets];
      copy[_activeCorner] = copy[_activeCorner] + Offset(dx, dy);
      _dstOffsets = copy;
    });
  }

  Matrix4 _computeHomographyMatrix(Size size) {
    if (size.width <= 0 || size.height <= 0) return Matrix4.identity();
    final src = [
      const Vec2(0, 0),
      Vec2(size.width, 0),
      Vec2(size.width, size.height),
      Vec2(0, size.height),
    ];
    final dst = [
      for (var i = 0; i < 4; i++)
        Vec2(src[i].x + _dstOffsets[i].dx, src[i].y + _dstOffsets[i].dy),
    ];
    try {
      final h = Homography3x3.fromFourPoints(src, dst);
      return Matrix4.fromList(h.toColumnMajor4x4());
    } catch (_) {
      return Matrix4.identity();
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
              '2. Tap "Calibrate" and drag the 4 corners (or nudge ±1 px) until the projected grid lines sit square with your mat.\n'
              '3. Verify the corner calibration square measures exact 2" × 2" / 5 × 5 cm with a physical ruler.\n'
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
    final doc = ref.watch(computedPatternProvider);
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final p = _palette;

    return Scaffold(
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
          final warp = _computeHomographyMatrix(size);

          final baseCorner = [
            const Offset(24, 24),
            Offset(size.width - 24, 24),
            Offset(size.width - 24, size.height - 24),
            Offset(24, size.height - 24),
          ];

          return Stack(
            children: [
              // Warped true-scale pattern canvas
              Positioned.fill(
                child: Transform(
                  transform: warp,
                  child: Transform.scale(
                    scaleX: _mirrorH ? -_manualScale : _manualScale,
                    scaleY: _manualScale,
                    child: RotatedBox(
                      quarterTurns: _quarterTurns,
                      child: CustomPaint(
                        size: size,
                        painter: PatternPainter(
                          document: doc,
                          unit: unit,
                          mode: PatternRenderMode.projector,
                          projectorPalette: _palette,
                          layers: PatternLayerVisibility(
                            showGrid: _calibrating,
                            showSeamShade: false,
                            showDimensions: !_calibrating,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Draggable 4-corner handles when calibrating
              if (_calibrating)
                for (var i = 0; i < 4; i++)
                  Positioned(
                    left: (baseCorner[i].dx + _dstOffsets[i].dx - 22).clamp(
                      0.0,
                      math.max(0.0, size.width - 44),
                    ),
                    top: (baseCorner[i].dy + _dstOffsets[i].dy - 22).clamp(
                      0.0,
                      math.max(0.0, size.height - 44),
                    ),
                    child: GestureDetector(
                      onTap: () => setState(() => _activeCorner = i),
                      onPanUpdate: (d) {
                        setState(() {
                          _activeCorner = i;
                          final copy = [..._dstOffsets];
                          copy[i] = copy[i] + d.delta;
                          _dstOffsets = copy;
                        });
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
                          ['TL', 'TR', 'BR', 'BL'][i],
                          style: TextStyle(
                            color: p.cutLine,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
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
                          onPressed: () => _nudgeActiveCorner(0, -1),
                          icon: const Icon(Icons.keyboard_arrow_up),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              color: p.cutLine,
                              onPressed: () => _nudgeActiveCorner(-1, 0),
                              icon: const Icon(Icons.keyboard_arrow_left),
                            ),
                            Text(
                              ['TL', 'TR', 'BR', 'BL'][_activeCorner],
                              style: TextStyle(
                                color: p.stitchLine,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              color: p.cutLine,
                              onPressed: () => _nudgeActiveCorner(1, 0),
                              icon: const Icon(Icons.keyboard_arrow_right),
                            ),
                          ],
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          color: p.cutLine,
                          onPressed: () => _nudgeActiveCorner(0, 1),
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
                  onPressed: _lastSize.width > 0 ? _resetCalibration : null,
                  icon: const Icon(Icons.restart_alt_rounded),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
