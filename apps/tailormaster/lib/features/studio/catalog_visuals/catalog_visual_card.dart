import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'backdrop_visual_painter.dart';
import 'body_visual_painter.dart';
import 'collar_visual_painter.dart';
import 'neck_visual_painter.dart';
import 'patch_visual_painter.dart';
import 'sleeve_visual_painter.dart';

/// Unified retina-crisp shaded visual thumbnail widget for all `195` catalog
/// cards across Blouses, Sleeves, Necklines, Collars, Back Drops & Patches.
class CatalogVisualPreview extends StatelessWidget {
  const CatalogVisualPreview.body({
    super.key,
    required this.family,
    this.opening = BlouseOpening.backOpen,
    this.hasPatti = true,
    this.baseColor,
  }) : sleeveStyle = null,
       neckStyle = null,
       collarStyle = null,
       backDropStyle = null,
       patchStyle = null,
       isFrontNeck = true;

  const CatalogVisualPreview.sleeve({
    super.key,
    required this.sleeveStyle,
    this.baseColor,
  }) : family = null,
       opening = BlouseOpening.backOpen,
       hasPatti = true,
       neckStyle = null,
       collarStyle = null,
       backDropStyle = null,
       patchStyle = null,
       isFrontNeck = true;

  const CatalogVisualPreview.neck({
    super.key,
    required this.neckStyle,
    required this.isFrontNeck,
    this.baseColor,
  }) : family = null,
       opening = BlouseOpening.backOpen,
       hasPatti = true,
       sleeveStyle = null,
       collarStyle = null,
       backDropStyle = null,
       patchStyle = null;

  const CatalogVisualPreview.collar({
    super.key,
    required this.collarStyle,
    this.baseColor,
  }) : family = null,
       opening = BlouseOpening.backOpen,
       hasPatti = true,
       sleeveStyle = null,
       neckStyle = null,
       backDropStyle = null,
       patchStyle = null,
       isFrontNeck = true;

  const CatalogVisualPreview.backDrop({
    super.key,
    required this.backDropStyle,
    this.baseColor,
  }) : family = null,
       opening = BlouseOpening.backOpen,
       hasPatti = true,
       sleeveStyle = null,
       neckStyle = null,
       collarStyle = null,
       patchStyle = null,
       isFrontNeck = true;

  const CatalogVisualPreview.patch({
    super.key,
    required this.patchStyle,
    this.baseColor,
  }) : family = null,
       opening = BlouseOpening.backOpen,
       hasPatti = true,
       sleeveStyle = null,
       neckStyle = null,
       collarStyle = null,
       backDropStyle = null,
       isFrontNeck = true;

  final BlouseFamily? family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle? sleeveStyle;
  final BasicNeckStyle? neckStyle;
  final bool isFrontNeck;
  final CollarStyle? collarStyle;
  final BackDropStyle? backDropStyle;
  final PatchStyle? patchStyle;
  final Color? baseColor;

  @override
  Widget build(BuildContext context) {
    final CustomPainter painter;
    if (family != null) {
      painter = BodyVisualPainter(
        family: family!,
        opening: opening,
        hasPatti: hasPatti,
        baseColor: baseColor,
      );
    } else if (sleeveStyle != null) {
      painter = SleeveVisualPainter(style: sleeveStyle!, baseColor: baseColor);
    } else if (neckStyle != null) {
      painter = NeckVisualPainter(
        style: neckStyle!,
        isFront: isFrontNeck,
        baseColor: baseColor,
      );
    } else if (collarStyle != null) {
      painter = CollarVisualPainter(style: collarStyle!, baseColor: baseColor);
    } else if (backDropStyle != null) {
      painter = BackDropVisualPainter(
        style: backDropStyle!,
        baseColor: baseColor,
      );
    } else {
      painter = PatchVisualPainter(style: patchStyle!, baseColor: baseColor);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CustomPaint(size: const Size(116, 102), painter: painter),
    );
  }
}
