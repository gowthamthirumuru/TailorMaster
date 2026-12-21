import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../catalog_visuals/composite_blouse_painter.dart';
import '../state/studio_session_provider.dart';
import 'fabric_swatches.dart';
import 'technical_sketch_painter.dart';

enum _PreviewMode { both, front, back }

/// Studio Step 2: Live Technical Sketch, Color Picker, Procedural Indian
/// Textile Swatches & Custom Fabric Photo Preview clipped inside blouse outline.
class SketchPreviewScreen extends ConsumerStatefulWidget {
  const SketchPreviewScreen({super.key});

  @override
  ConsumerState<SketchPreviewScreen> createState() =>
      _SketchPreviewScreenState();
}

class _SketchPreviewScreenState extends ConsumerState<SketchPreviewScreen> {
  _PreviewMode _mode = _PreviewMode.both;
  bool _realistic = true;
  double _hue = 210;
  double _lightness = 0.62;
  ui.Image? _decodedFabric;
  String? _loadedPath;
  int _decodeToken = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(studioSessionProvider);
      if (session.previewColorValue != null) {
        final hsl = HSLColor.fromColor(Color(session.previewColorValue!));
        setState(() {
          _hue = hsl.hue;
          _lightness = hsl.lightness.clamp(0.25, 0.90);
        });
      }
      _ensureDecoded(session.fabricImagePath);
    });
  }

  @override
  void dispose() {
    _decodeToken++;
    _decodedFabric?.dispose();
    _decodedFabric = null;
    super.dispose();
  }

  Future<void> _ensureDecoded(String? path) async {
    if (path == _loadedPath) return;
    _loadedPath = path;
    final token = ++_decodeToken;
    if (path == null) {
      _decodedFabric?.dispose();
      if (mounted) setState(() => _decodedFabric = null);
      return;
    }
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 512);
      final frame = await codec.getNextFrame();
      codec.dispose();
      if (!mounted || token != _decodeToken) {
        frame.image.dispose();
        return;
      }
      final prev = _decodedFabric;
      setState(() => _decodedFabric = frame.image);
      prev?.dispose();
    } catch (e) {
      debugPrint('TailorMaster: failed to decode fabric image: $e');
      if (mounted && token == _decodeToken) {
        final prev = _decodedFabric;
        setState(() => _decodedFabric = null);
        prev?.dispose();
      }
    }
  }

  Future<void> _pickFabricPhoto(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: source, maxWidth: 1024);
      if (picked == null) return;
      // Copy ephemeral image_picker file into persistent app storage so reloads never break.
      var targetPath = picked.path;
      try {
        final docs = await getApplicationDocumentsDirectory();
        final ext = picked.path.contains('.')
            ? picked.path.substring(picked.path.lastIndexOf('.'))
            : '.jpg';
        final dest = File(
          '${docs.path}${Platform.pathSeparator}fabric_${DateTime.now().millisecondsSinceEpoch}$ext',
        );
        await File(picked.path).copy(dest.path);
        targetPath = dest.path;
      } catch (e) {
        debugPrint('TailorMaster: using original picked path: $e');
      }
      if (!mounted) return;
      ref.read(studioSessionProvider.notifier).setFabricImage(targetPath);
      await _ensureDecoded(targetPath);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not pick image: $e')));
    }
  }

  void _applyHsl() {
    final col = HSLColor.fromAHSL(1.0, _hue, 0.58, _lightness).toColor();
    ref.read(studioSessionProvider.notifier).setPreviewColor(col.toARGB32());
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final notifier = ref.read(studioSessionProvider.notifier);
    final c = context.tmColors;
    final swatch = FabricSwatchId.byName(session.previewSwatchId);
    final fill = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);

    if (session.fabricImagePath != _loadedPath) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _ensureDecoded(session.fabricImagePath);
      });
    }

    Widget sketchFor(SketchViewSide side) => Column(
      children: [
        Expanded(
          child: CustomPaint(
            size: Size.infinite,
            painter: TechnicalSketchPainter(
              side: side,
              family: session.family,
              opening: session.opening,
              hasPatti: session.hasPatti,
              sleeveStyle: session.sleeveStyle,
              neckStyle: side == SketchViewSide.front
                  ? session.frontNeckStyle
                  : session.backNeckStyle,
              strokeColor: c.primary,
              fillColor: fill,
              swatch: swatch,
              fabricImage: _decodedFabric,
              fabricScale: session.fabricTileScale,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          side == SketchViewSide.front ? 'FRONT VIEW' : 'BACK VIEW',
          style: context.tmText.labelMedium?.copyWith(
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );

    final split = context.sizeClass.usesSplitPane;
    final previewPane = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TmSpace.md,
            TmSpace.sm,
            TmSpace.md,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<_PreviewMode>(
                  segments: const [
                    ButtonSegment(value: _PreviewMode.both, label: Text('Both')),
                    ButtonSegment(value: _PreviewMode.front, label: Text('Front')),
                    ButtonSegment(value: _PreviewMode.back, label: Text('Back')),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
              ),
              const SizedBox(width: TmSpace.xs),
              FilterChip(
                label: Text(_realistic ? 'Realistic' : 'Flat'),
                selected: _realistic,
                onSelected: (v) => setState(() => _realistic = v),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.md),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.md),
                child: switch (_mode) {
                  _PreviewMode.both => Row(
                    children: [
                      Expanded(
                        child: _realistic
                            ? _realisticFor(session, CompositeViewMode.front)
                            : sketchFor(SketchViewSide.front),
                      ),
                      Expanded(
                        child: _realistic
                            ? _realisticFor(session, CompositeViewMode.back)
                            : sketchFor(SketchViewSide.back),
                      ),
                    ],
                  ),
                  _PreviewMode.front => _realistic
                      ? _realisticFor(session, CompositeViewMode.front)
                      : sketchFor(SketchViewSide.front),
                  _PreviewMode.back => _realistic
                      ? _realisticFor(session, CompositeViewMode.back)
                      : sketchFor(SketchViewSide.back),
                },
              ),
            ),
          ),
        ),
      ],
    );

    final controlsPane = Container(
      padding: const EdgeInsets.fromLTRB(
        TmSpace.md,
        TmSpace.sm,
        TmSpace.md,
        TmSpace.md,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: split
            ? Border(left: BorderSide(color: c.borderSubtle))
            : Border(top: BorderSide(color: c.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text('Fabric & Color', style: context.tmText.titleMedium),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () {
                      notifier.clearPreviewFill();
                      setState(() {
                        _decodedFabric = null;
                        _loadedPath = null;
                      });
                    },
                    icon: const Icon(Icons.layers_clear_outlined, size: 16),
                    label: const Text('Clear'),
                  ),
                ],
              ),
              SizedBox(
                height: 46,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final sw in FabricSwatchId.values)
                      Padding(
                        padding: const EdgeInsets.only(right: TmSpace.xs),
                        child: _SwatchTile(
                          swatch: sw,
                          selected: swatch == sw,
                          onTap: () => notifier.setPreviewSwatch(sw.name),
                        ),
                      ),
                    OutlinedButton.icon(
                      onPressed: () => _pickFabricPhoto(ImageSource.gallery),
                      icon: const Icon(Icons.photo_outlined, size: 16),
                      label: const Text('Photo'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TmSpace.xs),
              Row(
                children: [
                  const SizedBox(width: 44, child: Text('Hue')),
                  Expanded(
                    child: Slider(
                      value: _hue,
                      max: 360,
                      activeColor: HSLColor.fromAHSL(
                        1,
                        _hue,
                        0.75,
                        0.5,
                      ).toColor(),
                      onChanged: (v) {
                        setState(() => _hue = v);
                        _applyHsl();
                      },
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const SizedBox(width: 44, child: Text('Tint')),
                  Expanded(
                    child: Slider(
                      value: _lightness,
                      min: 0.25,
                      max: 0.90,
                      onChanged: (v) {
                        setState(() => _lightness = v);
                        _applyHsl();
                      },
                    ),
                  ),
                ],
              ),
              if (swatch != null || _decodedFabric != null)
                Row(
                  children: [
                    const SizedBox(width: 44, child: Text('Scale')),
                    Expanded(
                      child: Slider(
                        value: session.fabricTileScale,
                        min: 0.4,
                        max: 2.5,
                        onChanged: notifier.setFabricTileScale,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: TmSpace.xs),
              Row(
                children: [
                  Expanded(
                    child: TmButton(
                      label: 'Edit Style',
                      variant: TmButtonVariant.secondary,
                      onPressed: () => context.pop(),
                    ),
                  ),
                  const SizedBox(width: TmSpace.sm),
                  Expanded(
                    flex: 2,
                    child: TmButton(
                      label: 'Next: Customer',
                      trailingIcon: Icons.arrow_forward,
                      fullWidth: true,
                      onPressed: () => context.push('/studio/customer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Style Preview')),
      body: split
          ? Row(
              children: [
                Expanded(child: previewPane),
                SizedBox(width: 380, child: controlsPane),
              ],
            )
          : Column(
              children: [
                Expanded(child: previewPane),
                controlsPane,
              ],
            ),
    );
  }

  Widget _realisticFor(StudioSessionState session, CompositeViewMode mode) =>
      Column(
        children: [
          Expanded(
            child: CustomPaint(
              size: Size.infinite,
              painter: CompositeBlousePainter(
                view: mode,
                family: session.family,
                opening: session.opening,
                hasPatti: session.hasPatti,
                sleeveStyle: session.sleeveStyle,
                frontNeckStyle: session.frontNeckStyle,
                backNeckStyle: session.backNeckStyle,
                collarStyle: session.collarStyle,
                backDropStyle: session.backDropStyle,
                patchStyle: session.patchStyle,
                baseColor: session.previewColorValue == null
                    ? null
                    : Color(session.previewColorValue!),
                swatch: FabricSwatchId.byName(session.previewSwatchId),
                fabricImage: _decodedFabric,
                fabricTileScale: session.fabricTileScale,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            mode == CompositeViewMode.front ? 'FRONT' : 'BACK',
            style: context.tmText.labelSmall,
          ),
        ],
      );
}

class _SwatchTile extends StatelessWidget {
  const _SwatchTile({
    required this.swatch,
    required this.selected,
    required this.onTap,
  });

  final FabricSwatchId swatch;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          borderRadius: TmRadius.inputAll,
          border: Border.all(
            color: selected
                ? context.tmColors.borderStrong
                : context.tmColors.borderSubtle,
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: CustomPaint(painter: _MiniSwatchPainter(swatch)),
      ),
    );
  }
}

class _MiniSwatchPainter extends CustomPainter {
  const _MiniSwatchPainter(this.swatch);
  final FabricSwatchId swatch;

  @override
  void paint(Canvas canvas, Size size) {
    paintFabricSwatch(canvas, Offset.zero & size, swatch, scale: 0.7);
  }

  @override
  bool shouldRepaint(covariant _MiniSwatchPainter oldDelegate) =>
      oldDelegate.swatch != swatch;
}
