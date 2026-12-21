import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'fabric_swatches.dart';

enum SketchViewSide { front, back }

/// Crisp parametric 2D flat technical sketch for a blouse, responding live to
/// family (`3-Dart`/`4-Dart`/`Princess`/`Katori`/`Sabyasachi`), opening
/// (`FO`/`BO`), `hasPatti`, sleeve length, front/back neckline shape, solid
/// color fill, procedural fabric swatch, or clipped custom fabric photo!
class TechnicalSketchPainter extends CustomPainter {
  const TechnicalSketchPainter({
    required this.side,
    required this.family,
    required this.opening,
    required this.hasPatti,
    required this.sleeveStyle,
    required this.neckStyle,
    this.strokeColor = const Color(0xFF162A46),
    this.fillColor,
    this.swatch,
    this.fabricImage,
    this.fabricScale = 1.0,
    this.highlightNeckOnly = false,
    this.highlightSleeveOnly = false,
  });

  final SketchViewSide side;
  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle sleeveStyle;
  final BasicNeckStyle neckStyle;
  final Color strokeColor;
  final Color? fillColor;
  final FabricSwatchId? swatch;
  final ui.Image? fabricImage;
  final double fabricScale;
  final bool highlightNeckOnly;
  final bool highlightSleeveOnly;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final unit = w < h ? w : h;

    // Proportion metrics
    final topY = h * 0.16;
    final hemY = h * 0.80;
    final bodyHalfW = unit * 0.25;
    final neckHalfW = switch (neckStyle) {
      BasicNeckStyle.boat ||
      BasicNeckStyle.offShoulderStraight => bodyHalfW * 0.72,
      BasicNeckStyle.close ||
      BasicNeckStyle.jewelCrew ||
      BasicNeckStyle.chokerHighBand => bodyHalfW * 0.34,
      BasicNeckStyle.wideU || BasicNeckStyle.wideSquare => bodyHalfW * 0.64,
      BasicNeckStyle.halterTaper => bodyHalfW * 0.28,
      _ => bodyHalfW * 0.52,
    };
    final neckDepth = switch (neckStyle) {
      BasicNeckStyle.close ||
      BasicNeckStyle.jewelCrew ||
      BasicNeckStyle.chokerHighBand => (hemY - topY) * 0.14,
      BasicNeckStyle.boat ||
      BasicNeckStyle.offShoulderStraight => (hemY - topY) * 0.20,
      BasicNeckStyle.plungeV ||
      BasicNeckStyle.deepSweetheart => (hemY - topY) * 0.66,
      BasicNeckStyle.uDeep || BasicNeckStyle.wideU =>
        side == SketchViewSide.back
            ? (hemY - topY) * 0.68
            : (hemY - topY) * 0.50,
      _ =>
        side == SketchViewSide.back
            ? (hemY - topY) * 0.62
            : (hemY - topY) * 0.46,
    };
    final neckBotY = topY + neckDepth;
    final shoulderOutX = bodyHalfW * 1.04;
    final armholeY = topY + (hemY - topY) * 0.42;

    // Keep flare silhouettes comfortably inside narrow canvases.
    final sleeveMax = unit * 0.22;
    final (slvOutDx, slvDropDy, slvCuffDx) = switch (sleeveStyle) {
      BasicSleeveStyle.sleeveless ||
      BasicSleeveStyle.spaghettiStrap => (0.0, 0.0, 0.0),
      BasicSleeveStyle.cap ||
      BasicSleeveStyle.boxPleatCap => (unit * 0.10, unit * 0.09, unit * 0.03),
      BasicSleeveStyle.short ||
      BasicSleeveStyle.petal ||
      BasicSleeveStyle.flutterButterfly => (unit * 0.14, unit * 0.15, unit * 0.04),
      BasicSleeveStyle.basic ||
      BasicSleeveStyle.singleRuffleFrill => (unit * 0.17, unit * 0.22, unit * 0.05),
      BasicSleeveStyle.elbow ||
      BasicSleeveStyle.tulip ||
      BasicSleeveStyle.coldShoulder ||
      BasicSleeveStyle.keyholeSleeve ||
      BasicSleeveStyle.maggamFramedElbow ||
      BasicSleeveStyle.bowTieCuff ||
      BasicSleeveStyle.smockedElastic ||
      BasicSleeveStyle.doubleMultiTierRuffle => (unit * 0.19, unit * 0.32, unit * 0.06),
      BasicSleeveStyle.threeQuarter ||
      BasicSleeveStyle.lantern ||
      BasicSleeveStyle.doublePuff ||
      BasicSleeveStyle.dolmanBatwing ||
      BasicSleeveStyle.kimonoRaglan => (unit * 0.20, unit * 0.44, unit * 0.07),
      BasicSleeveStyle.full ||
      BasicSleeveStyle.victorian ||
      BasicSleeveStyle.legOfMutton ||
      BasicSleeveStyle.juliet ||
      BasicSleeveStyle.plieguesAccordion ||
      BasicSleeveStyle.shirtCuffed ||
      BasicSleeveStyle.gauntletForearm ||
      BasicSleeveStyle.slitOpenForearm ||
      BasicSleeveStyle.oneShoulderDrape => (unit * 0.20, unit * 0.54, unit * 0.075),
      BasicSleeveStyle.puff ||
      BasicSleeveStyle.elbowPuff ||
      BasicSleeveStyle.megaPuff ||
      BasicSleeveStyle.balloonBulb => (unit * 0.21, unit * 0.24, unit * 0.07),
      BasicSleeveStyle.bell ||
      BasicSleeveStyle.elbowBell ||
      BasicSleeveStyle.doubleTieredBell ||
      BasicSleeveStyle.umbrellaCircular ||
      BasicSleeveStyle.capeMiniCloak => (sleeveMax, unit * 0.34, -unit * 0.02),
      BasicSleeveStyle.bishop => (unit * 0.21, unit * 0.48, unit * 0.09),
      BasicSleeveStyle.angel => (sleeveMax, unit * 0.18, -unit * 0.015),
    };

    Path buildSilhouette() {
      final path = Path()..moveTo(cx - shoulderOutX, topY);
      // Shoulder left -> Neck left
      path.lineTo(cx - neckHalfW, topY);
      // Neck cutout curve
      _addNeckPath(path, cx, topY, neckHalfW, neckBotY, neckStyle);
      // Neck right -> Shoulder right
      path.lineTo(cx + shoulderOutX, topY);
      // Right sleeve
      path.quadraticBezierTo(
        cx + shoulderOutX + slvOutDx * 0.55,
        topY + slvDropDy * 0.18,
        cx + shoulderOutX + slvOutDx,
        topY + slvDropDy,
      );
      path.lineTo(
        cx + shoulderOutX + slvOutDx - slvCuffDx,
        topY + slvDropDy + unit * 0.07,
      );
      path.lineTo(cx + bodyHalfW * 0.98, armholeY);
      // Right side seam -> hem
      path.lineTo(cx + bodyHalfW * 0.88, hemY);
      path.lineTo(cx - bodyHalfW * 0.88, hemY);
      path.lineTo(cx - bodyHalfW * 0.98, armholeY);
      // Left sleeve
      path.lineTo(
        cx - shoulderOutX - slvOutDx + slvCuffDx,
        topY + slvDropDy + unit * 0.07,
      );
      path.lineTo(cx - shoulderOutX - slvOutDx, topY + slvDropDy);
      path.quadraticBezierTo(
        cx - shoulderOutX - slvOutDx * 0.55,
        topY + slvDropDy * 0.18,
        cx - shoulderOutX,
        topY,
      );
      path.close();
      return path;
    }

    final silhouette = buildSilhouette();
    final bounds = silhouette.getBounds();

    // 1. Fill interior (custom photo > procedural swatch > solid color > white)
    canvas.save();
    canvas.clipPath(silhouette);
    if (fabricImage != null) {
      final imgScale = (0.35 * fabricScale).clamp(0.12, 1.5);
      final matrix = Matrix4.identity()
        ..scaleByDouble(imgScale, imgScale, 1, 1);
      final shader = ImageShader(
        fabricImage!,
        TileMode.repeated,
        TileMode.repeated,
        matrix.storage,
      );
      canvas.drawRect(bounds, Paint()..shader = shader);
    } else if (swatch != null) {
      paintFabricSwatch(canvas, bounds, swatch!, scale: fabricScale);
    } else {
      canvas.drawRect(bounds, Paint()..color = fillColor ?? Colors.white);
    }
    canvas.restore();

    // 2. Main outline
    final outline = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (unit * 0.011).clamp(1.2, 2.4)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(silhouette, outline);

    // 3. Armhole seams
    final detail = Paint()
      ..color = strokeColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (unit * 0.007).clamp(0.8, 1.6)
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx - shoulderOutX, topY),
      Offset(cx - bodyHalfW * 0.98, armholeY),
      detail,
    );
    canvas.drawLine(
      Offset(cx + shoulderOutX, topY),
      Offset(cx + bodyHalfW * 0.98, armholeY),
      detail,
    );

    if (highlightSleeveOnly) {
      final slvHi = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6;
      canvas.drawLine(
        Offset(cx + shoulderOutX, topY),
        Offset(cx + shoulderOutX + slvOutDx, topY + slvDropDy),
        slvHi,
      );
    }

    if (highlightNeckOnly) {
      final neckPath = Path()..moveTo(cx - neckHalfW, topY);
      _addNeckPath(neckPath, cx, topY, neckHalfW, neckBotY, neckStyle);
      canvas.drawPath(
        neckPath,
        Paint()
          ..color = const Color(0xFFB88A2E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }

    // 4. Construction lines (opening placket, darts/princess/katori, cross patti)
    final hasOpeningHere =
        (side == SketchViewSide.front && opening == BlouseOpening.frontOpen) ||
        (side == SketchViewSide.back && opening == BlouseOpening.backOpen);
    if (hasOpeningHere) {
      canvas.drawLine(Offset(cx, neckBotY), Offset(cx, hemY), detail);
      // Small hook/button dots along placket
      final dotCount = 3;
      for (var i = 1; i <= dotCount; i++) {
        final dy = neckBotY + (hemY - neckBotY) * (i / (dotCount + 1));
        canvas.drawCircle(
          Offset(cx, dy),
          unit * 0.011,
          Paint()..color = strokeColor,
        );
      }
    }

    if (side == SketchViewSide.back) {
      // Two classic vertical back waist darts
      for (final sign in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(cx + sign * bodyHalfW * 0.44, hemY),
          Offset(cx + sign * bodyHalfW * 0.44, hemY - (hemY - armholeY) * 0.56),
          detail,
        );
      }
      return;
    }

    // Front styling details
    final pattiY = hemY - (hemY - topY) * 0.16;
    if (hasPatti) {
      final p = Path()
        ..moveTo(cx - bodyHalfW * 0.90, pattiY)
        ..quadraticBezierTo(
          cx,
          pattiY + unit * 0.035,
          cx + bodyHalfW * 0.90,
          pattiY,
        );
      canvas.drawPath(p, detail);
    }

    final dartTopY = topY + (hemY - topY) * 0.56;
    for (final sign in const [-1.0, 1.0]) {
      final apexX = cx + sign * bodyHalfW * 0.40;
      if (family == BlouseFamily.princess ||
          family == BlouseFamily.sabyasachi) {
        final curve = Path()
          ..moveTo(cx + sign * bodyHalfW * 0.92, (topY + armholeY) * 0.55)
          ..quadraticBezierTo(apexX, dartTopY, apexX, hasPatti ? pattiY : hemY);
        canvas.drawPath(curve, detail);
      } else if (family == BlouseFamily.katori) {
        final katoriTopX =
            cx + sign * (neckHalfW * 0.72).clamp(4.0, bodyHalfW * 0.80);
        final cup = Path()
          ..moveTo(katoriTopX, topY + neckDepth * 0.55)
          ..quadraticBezierTo(
            apexX + sign * bodyHalfW * 0.25,
            dartTopY,
            cx + sign * 2,
            hasPatti ? pattiY : hemY,
          );
        canvas.drawPath(cup, detail);
      } else {
        // 3-Dart / 4-Dart main lower dart + armhole dart + hook dart
        canvas.drawLine(
          Offset(apexX, hasPatti ? pattiY : hemY),
          Offset(apexX, dartTopY),
          detail,
        );
        canvas.drawLine(
          Offset(
            cx + sign * bodyHalfW * 0.94,
            armholeY - (armholeY - topY) * 0.12,
          ),
          Offset(apexX + sign * bodyHalfW * 0.12, dartTopY - unit * 0.03),
          detail,
        );
        canvas.drawLine(
          Offset(cx + sign * bodyHalfW * 0.06, dartTopY),
          Offset(apexX - sign * bodyHalfW * 0.12, dartTopY),
          detail,
        );
        if (family == BlouseFamily.fourDart) {
          canvas.drawLine(
            Offset(cx + sign * bodyHalfW * 0.92, (armholeY + hemY) * 0.48),
            Offset(apexX + sign * bodyHalfW * 0.16, dartTopY + unit * 0.02),
            detail,
          );
        }
      }
    }
  }

  void _addNeckPath(
    Path path,
    double cx,
    double topY,
    double neckHalfW,
    double neckBotY,
    BasicNeckStyle style,
  ) {
    switch (style) {
      case BasicNeckStyle.vNeck ||
          BasicNeckStyle.plungeV ||
          BasicNeckStyle.halterTaper:
        path.lineTo(cx, neckBotY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.curvedV:
        final depth = neckBotY - topY;
        path.quadraticBezierTo(
          cx - neckHalfW * 0.35,
          topY + depth * 0.88,
          cx,
          neckBotY,
        );
        path.quadraticBezierTo(
          cx + neckHalfW * 0.35,
          topY + depth * 0.88,
          cx + neckHalfW,
          topY,
        );
      case BasicNeckStyle.square:
        path.lineTo(cx - neckHalfW, neckBotY);
        path.lineTo(cx + neckHalfW, neckBotY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.roundSquare:
        final r = neckHalfW * 0.35;
        path.lineTo(cx - neckHalfW, neckBotY - r);
        path.quadraticBezierTo(
          cx - neckHalfW,
          neckBotY,
          cx - neckHalfW + r,
          neckBotY,
        );
        path.lineTo(cx + neckHalfW - r, neckBotY);
        path.quadraticBezierTo(
          cx + neckHalfW,
          neckBotY,
          cx + neckHalfW,
          neckBotY - r,
        );
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.sweetheart:
        final depth = neckBotY - topY;
        path.cubicTo(
          cx - neckHalfW * 0.95,
          topY + depth * 0.85,
          cx - neckHalfW * 0.35,
          topY + depth * 0.55,
          cx,
          neckBotY,
        );
        path.cubicTo(
          cx + neckHalfW * 0.35,
          topY + depth * 0.55,
          cx + neckHalfW * 0.95,
          topY + depth * 0.85,
          cx + neckHalfW,
          topY,
        );
      case BasicNeckStyle.matka || BasicNeckStyle.pan:
        final bulge = style == BasicNeckStyle.matka ? 1.25 : 1.15;
        final depth = neckBotY - topY;
        path.cubicTo(
          cx - neckHalfW * bulge,
          topY + depth * 0.45,
          cx - neckHalfW * bulge,
          neckBotY,
          cx,
          neckBotY,
        );
        path.cubicTo(
          cx + neckHalfW * bulge,
          neckBotY,
          cx + neckHalfW * bulge,
          topY + depth * 0.45,
          cx + neckHalfW,
          topY,
        );
      case BasicNeckStyle.pentagon:
        final midY = topY + (neckBotY - topY) * 0.65;
        path.lineTo(cx - neckHalfW, midY);
        path.lineTo(cx, neckBotY);
        path.lineTo(cx + neckHalfW, midY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.glass:
        final midY = topY + (neckBotY - topY) * 0.55;
        path.lineTo(cx - neckHalfW * 1.08, midY);
        path.lineTo(cx - neckHalfW * 0.68, neckBotY);
        path.lineTo(cx + neckHalfW * 0.68, neckBotY);
        path.lineTo(cx + neckHalfW * 1.08, midY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.keyhole:
        final depth = neckBotY - topY;
        path.quadraticBezierTo(
          cx - neckHalfW * 0.4,
          topY + depth * 0.25,
          cx - neckHalfW * 0.22,
          topY + depth * 0.35,
        );
        path.cubicTo(
          cx - neckHalfW * 0.95,
          topY + depth * 0.55,
          cx - neckHalfW * 0.65,
          neckBotY,
          cx,
          neckBotY,
        );
        path.cubicTo(
          cx + neckHalfW * 0.65,
          neckBotY,
          cx + neckHalfW * 0.95,
          topY + depth * 0.55,
          cx + neckHalfW * 0.22,
          topY + depth * 0.35,
        );
        path.quadraticBezierTo(
          cx + neckHalfW * 0.4,
          topY + depth * 0.25,
          cx + neckHalfW,
          topY,
        );
      case BasicNeckStyle.round ||
          BasicNeckStyle.uDeep ||
          BasicNeckStyle.wideU ||
          BasicNeckStyle.scoop ||
          BasicNeckStyle.jewelCrew ||
          BasicNeckStyle.chokerHighBand ||
          BasicNeckStyle.boat ||
          BasicNeckStyle.close ||
          BasicNeckStyle.offShoulderStraight:
        path.cubicTo(
          cx - neckHalfW,
          neckBotY,
          cx + neckHalfW,
          neckBotY,
          cx + neckHalfW,
          topY,
        );
      case BasicNeckStyle.wideSquare || BasicNeckStyle.trapezoid:
        final botScale = style == BasicNeckStyle.trapezoid ? 0.62 : 1.08;
        path.lineTo(cx - neckHalfW * botScale, neckBotY);
        path.lineTo(cx + neckHalfW * botScale, neckBotY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.hexagonDiamond ||
          BasicNeckStyle.potDiamondDrop ||
          BasicNeckStyle.kiteArch:
        final midY = topY + (neckBotY - topY) * 0.52;
        path.lineTo(cx - neckHalfW * 1.18, midY);
        path.lineTo(cx, neckBotY);
        path.lineTo(cx + neckHalfW * 1.18, midY);
        path.lineTo(cx + neckHalfW, topY);
      case BasicNeckStyle.potClassic ||
          BasicNeckStyle.potTearPoint ||
          BasicNeckStyle.potPointedBase ||
          BasicNeckStyle.potBellTriangle ||
          BasicNeckStyle.potDomeSquare ||
          BasicNeckStyle.potScallopedBase ||
          BasicNeckStyle.doublePaan ||
          BasicNeckStyle.lotusPetal ||
          BasicNeckStyle.templeGopuram:
        final depth = neckBotY - topY;
        path.cubicTo(
          cx - neckHalfW * 1.28,
          topY + depth * 0.42,
          cx - neckHalfW * 1.18,
          neckBotY,
          cx,
          neckBotY,
        );
        path.cubicTo(
          cx + neckHalfW * 1.18,
          neckBotY,
          cx + neckHalfW * 1.28,
          topY + depth * 0.42,
          cx + neckHalfW,
          topY,
        );
      default:
        path.cubicTo(
          cx - neckHalfW * 0.92,
          neckBotY,
          cx + neckHalfW * 0.92,
          neckBotY,
          cx + neckHalfW,
          topY,
        );
    }
  }

  @override
  bool shouldRepaint(covariant TechnicalSketchPainter oldDelegate) =>
      oldDelegate.side != side ||
      oldDelegate.family != family ||
      oldDelegate.opening != opening ||
      oldDelegate.hasPatti != hasPatti ||
      oldDelegate.sleeveStyle != sleeveStyle ||
      oldDelegate.neckStyle != neckStyle ||
      oldDelegate.strokeColor != strokeColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.swatch != swatch ||
      oldDelegate.fabricImage != fabricImage ||
      oldDelegate.fabricScale != fabricScale ||
      oldDelegate.highlightNeckOnly != highlightNeckOnly ||
      oldDelegate.highlightSleeveOnly != highlightSleeveOnly;
}
