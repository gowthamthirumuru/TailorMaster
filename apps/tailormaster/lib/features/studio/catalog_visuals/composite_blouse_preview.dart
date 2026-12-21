import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/theme/tokens.dart';
import '../state/studio_session_provider.dart';
import '../step2_sketch_preview/fabric_swatches.dart';
import 'composite_blouse_painter.dart';
import 'flat_kit_core.dart';

enum CompositePaneSelection { front, both, back }

/// Pinned live composite blouse preview showing the **complete assembled
/// blouse** updating instantaneously on every tap across Body, Sleeve, Front
/// Neck, Back Neck, Collar, Back Drop, Patch & Fabric Color (Phase 3).
class CompositeBlousePreview extends StatelessWidget {
  const CompositeBlousePreview({
    super.key,
    required this.session,
    required this.viewMode,
    required this.onViewModeChanged,
    required this.onColorChanged,
    this.compact = true,
    this.onExpandTap,
  });

  final StudioSessionState session;
  final CompositePaneSelection viewMode;
  final ValueChanged<CompositePaneSelection> onViewModeChanged;
  final ValueChanged<int?> onColorChanged;
  final bool compact;
  final VoidCallback? onExpandTap;

  static const List<int> _quickSilkColors = [
    0xFF1E3A5F, // Royal Navy
    0xFF8C2435, // Bridal Maroon
    0xFF1B5E4B, // Emerald Silk
    0xFF6B2D6E, // Jamun Purple
    0xFFB36B1B, // Antique Mustard
    0xFFC94C6A, // Rani Rose
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final swatch = FabricSwatchId.byName(session.previewSwatchId);
    final tint = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);

    final activeTags = <String>[
      session.family.label.replaceFirst('★ ', ''),
      session.sleeveStyle.label,
      if (session.collarStyle != CollarStyle.none) session.collarStyle.label,
      if (session.backDropStyle != BackDropStyle.none) session.backDropStyle.label,
      if (session.patchStyle != PatchStyle.none) session.patchStyle.label,
    ];

    return Container(
      margin: compact
          ? const EdgeInsets.fromLTRB(TmSpace.md, TmSpace.xs, TmSpace.md, 0)
          : const EdgeInsets.all(TmSpace.lg),
      decoration: BoxDecoration(
        color: FlatKitPalette.paper,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 6, 2),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'LIVE BLOUSE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tmText.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: c.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _ViewPill(
                  label: 'Front',
                  selected: viewMode == CompositePaneSelection.front,
                  onTap: () => onViewModeChanged(CompositePaneSelection.front),
                ),
                const SizedBox(width: 3),
                _ViewPill(
                  label: 'Both',
                  selected: viewMode == CompositePaneSelection.both,
                  onTap: () => onViewModeChanged(CompositePaneSelection.both),
                ),
                const SizedBox(width: 3),
                _ViewPill(
                  label: 'Back',
                  selected: viewMode == CompositePaneSelection.back,
                  onTap: () => onViewModeChanged(CompositePaneSelection.back),
                ),
                if (onExpandTap != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.all(4),
                    constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                    iconSize: 16,
                    tooltip: 'Open Full Preview',
                    icon: const Icon(Icons.open_in_full),
                    onPressed: onExpandTap,
                  ),
              ],
            ),
          ),
          if (compact)
            SizedBox(
              height: 126,
              child: _renderCanvases(tint, swatch),
            )
          else
            Expanded(child: _renderCanvases(tint, swatch)),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 2, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    activeTags.join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tmText.labelSmall?.copyWith(
                      color: c.inkSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                for (final col in _quickSilkColors)
                  GestureDetector(
                    onTap: () => onColorChanged(col),
                    child: Container(
                      width: 15,
                      height: 15,
                      margin: const EdgeInsets.only(left: 4),
                      decoration: BoxDecoration(
                        color: Color(col),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: session.previewColorValue == col
                              ? FlatKitPalette.ink
                              : Colors.black12,
                          width: session.previewColorValue == col ? 2.2 : 1.0,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _renderCanvases(Color? tint, FabricSwatchId? swatch) {
    Widget single(CompositeViewMode mode, String label) => Expanded(
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: CustomPaint(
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
                  baseColor: tint,
                  swatch: swatch,
                  fabricTileScale: session.fabricTileScale,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1E3A5F),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Row(
      children: [
        if (viewMode == CompositePaneSelection.front ||
            viewMode == CompositePaneSelection.both)
          single(CompositeViewMode.front, 'FRONT'),
        if (viewMode == CompositePaneSelection.back ||
            viewMode == CompositePaneSelection.both)
          single(CompositeViewMode.back, 'BACK'),
      ],
    );
  }
}

class _ViewPill extends StatelessWidget {
  const _ViewPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? c.primary : Colors.white.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? c.primary : c.borderSubtle,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : c.inkSecondary,
          ),
        ),
      ),
    );
  }
}
