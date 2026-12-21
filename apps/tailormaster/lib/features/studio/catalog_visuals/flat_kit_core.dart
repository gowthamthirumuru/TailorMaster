import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

/// Shared **TailorTrix-style white-background vector technical flat** drawing
/// grammar reused identically by BOTH catalog picker cards AND the Live Blouse
/// composite preview (Wave 1).
///
/// Design principles:
/// - Pure white interior (`#FFFFFF`) on picker cards for effortless readability.
/// - Crisp blueprint-navy outlines (`#173B5E`, rounded caps/joins).
/// - Clean secondary seam/dart lines (`#355C85`).
/// - Subtle cool slate-blue (`#DCE7F2`) or muted rose (`#F0DCE1`) fills strictly
///   to highlight the active feature (collar, patch, contrast belt/yoke).
/// - ZERO flat peach/tan skin blocks.
class FlatKitPalette {
  const FlatKitPalette._();

  static const Color paper = Color(0xFFFFFFFF);
  static const Color cardFrame = Color(0xFFF9FAFC);
  static const Color ink = Color(0xFF173B5E);
  static const Color seam = Color(0xFF355C85);
  static const Color faintShadow = Color(0xFFE6EDF4);
  static const Color featureBlue = Color(0xFFDCE8F3);
  static const Color featureRose = Color(0xFFECDCE0);
  static const Color featureGold = Color(0xFFE8C872);
  static const Color goldStroke = Color(0xFF9C7622);
  static const Color netStroke = Color(0xFF7B93AC);

  static Paint outline({double width = 1.65, Color color = ink}) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;

  static Paint seamLine({double width = 1.15, Color color = seam}) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..isAntiAlias = true;

  static Paint fill(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.fill
    ..isAntiAlias = true;

  static void paintCardBackground(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    canvas.drawRRect(r, fill(paper));
  }

  /// Soft translucent net hatching for sheer mesh neck/back panels.
  static void paintMeshHatch(Canvas canvas, Path clipPath, Rect bounds) {
    canvas.save();
    canvas.clipPath(clipPath);
    canvas.drawRect(bounds, fill(const Color(0xFFF4F7FA)));
    final p = seamLine(width: 0.65, color: netStroke.withValues(alpha: 0.55));
    const step = 4.6;
    for (var x = bounds.left - bounds.height; x < bounds.right + bounds.height; x += step) {
      canvas.drawLine(Offset(x, bounds.top), Offset(x + bounds.height, bounds.bottom), p);
      canvas.drawLine(Offset(x + bounds.height, bounds.top), Offset(x, bounds.bottom), p);
    }
    canvas.restore();
  }

  /// Small clean button / potli dot.
  static void drawButtonDot(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(center, r, fill(paper));
    canvas.drawCircle(center, r, outline(width: 1.0));
  }

  /// Subtle curved line inside the neck hollow indicating back collar depth.
  static void drawHollowHintArc(
    Canvas canvas,
    double cx,
    double topY,
    double halfW,
    double dip,
  ) {
    final p = Path()
      ..moveTo(cx - halfW * 0.9, topY)
      ..quadraticBezierTo(cx, topY + dip, cx + halfW * 0.9, topY);
    canvas.drawPath(p, seamLine(width: 0.75, color: const Color(0xFFB3C3D4)));
  }

  /// Tiny regular polygon path helper (hexagons, diamonds, stars).
  static Path polygon(Offset c, double r, int sides, {double rot = 0}) {
    final path = Path();
    for (var i = 0; i < sides; i++) {
      final a = rot + (math.pi * 2 * i / sides);
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }

  static Path star(Offset c, double outerR, double innerR, int points) {
    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? outerR : innerR;
      final a = -math.pi / 2 + math.pi * i / points;
      final pt = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    return path..close();
  }
}

/// Standard anatomical proportions of a TailorTrix-style flat blouse bodice.
class FlatBodiceBox {
  const FlatBodiceBox({
    required this.cx,
    required this.topY,
    required this.armY,
    required this.bustY,
    required this.pattiY,
    required this.hemY,
    required this.shW,
    required this.chestW,
    required this.waistW,
  });

  final double cx;
  final double topY;
  final double armY;
  final double bustY;
  final double pattiY;
  final double hemY;
  final double shW; // half shoulder span
  final double chestW; // half chest span at underarm
  final double waistW; // half waist span at hem

  double get height => hemY - topY;
  double get shoulderSlopeY => topY + height * 0.055;
}

/// Neck half-width ratio tailored accurately to every one of the 48 necklines.
double neckHalfWidthFor(BasicNeckStyle style, double shW, {CollarStyle collar = CollarStyle.none}) {
  if (collar != CollarStyle.none && isHighStandCollar(collar)) {
    return shW * 0.44;
  }
  return switch (style) {
    BasicNeckStyle.boat => shW * 0.79,
    BasicNeckStyle.offShoulderStraight => shW * 0.82,
    BasicNeckStyle.asymmetricDiagonal => shW * 0.62,
    BasicNeckStyle.wideU || BasicNeckStyle.wideSquare => shW * 0.68,
    BasicNeckStyle.scoop => shW * 0.59,
    BasicNeckStyle.trapezoid => shW * 0.58,
    BasicNeckStyle.deepSweetheart => shW * 0.56,
    BasicNeckStyle.plungeV => shW * 0.49,
    BasicNeckStyle.jewelCrew => shW * 0.47,
    BasicNeckStyle.close || BasicNeckStyle.chokerHighBand => shW * 0.42,
    BasicNeckStyle.halterTaper => shW * 0.34,
    BasicNeckStyle.queenAnneFramed || BasicNeckStyle.threePointCurve => shW * 0.58,
    _ => shW * 0.54,
  };
}

/// Neck depth ratio tailored accurately to front vs back & active collar.
double neckBottomYFor(
  BasicNeckStyle style,
  double topY,
  double hemY, {
  required bool isFront,
  CollarStyle collar = CollarStyle.none,
}) {
  final h = hemY - topY;
  if (collar != CollarStyle.none && isHighStandCollar(collar)) {
    return topY + h * (isFront ? 0.16 : 0.08);
  }
  final ratio = switch (style) {
    BasicNeckStyle.close => isFront ? 0.18 : 0.11,
    BasicNeckStyle.jewelCrew => isFront ? 0.27 : 0.16,
    BasicNeckStyle.chokerHighBand => isFront ? 0.14 : 0.09,
    BasicNeckStyle.boat => isFront ? 0.20 : 0.17,
    BasicNeckStyle.offShoulderStraight => isFront ? 0.24 : 0.20,
    BasicNeckStyle.asymmetricDiagonal => isFront ? 0.48 : 0.56,
    BasicNeckStyle.plungeV => isFront ? 0.60 : 0.72,
    BasicNeckStyle.deepSweetheart => isFront ? 0.58 : 0.68,
    BasicNeckStyle.sweetheart => isFront ? 0.48 : 0.58,
    BasicNeckStyle.scallopedSweetheart => isFront ? 0.48 : 0.58,
    BasicNeckStyle.scallopedRound => isFront ? 0.48 : 0.58,
    BasicNeckStyle.crownScallop => isFront ? 0.50 : 0.60,
    BasicNeckStyle.ribbonPinch => isFront ? 0.50 : 0.60,
    BasicNeckStyle.pentagon => isFront ? 0.48 : 0.58,
    BasicNeckStyle.glass => isFront ? 0.48 : 0.58,
    BasicNeckStyle.hexagonDiamond => isFront ? 0.50 : 0.60,
    BasicNeckStyle.kiteArch => isFront ? 0.52 : 0.62,
    BasicNeckStyle.vNeck => isFront ? 0.48 : 0.60,
    BasicNeckStyle.curvedV => isFront ? 0.50 : 0.62,
    BasicNeckStyle.square => isFront ? 0.43 : 0.58,
    BasicNeckStyle.roundSquare => isFront ? 0.44 : 0.58,
    BasicNeckStyle.wideSquare => isFront ? 0.38 : 0.52,
    BasicNeckStyle.trapezoid => isFront ? 0.44 : 0.56,
    BasicNeckStyle.keyhole => isFront ? 0.50 : 0.62,
    BasicNeckStyle.keyholeRound => isFront ? 0.50 : 0.62,
    BasicNeckStyle.invertedV => isFront ? 0.48 : 0.58,
    BasicNeckStyle.threePointCurve => isFront ? 0.50 : 0.60,
    BasicNeckStyle.queenAnneFramed => isFront ? 0.52 : 0.62,
    BasicNeckStyle.templeGopuram => isFront ? 0.54 : 0.64,
    BasicNeckStyle.cowlDraped => isFront ? 0.48 : 0.56,
    BasicNeckStyle.halterTaper => isFront ? 0.44 : 0.50,
    BasicNeckStyle.crescentSplit => isFront ? 0.38 : 0.46,
    BasicNeckStyle.origamiVFold => isFront ? 0.50 : 0.60,
    BasicNeckStyle.pan => isFront ? 0.50 : 0.60,
    BasicNeckStyle.doublePaan => isFront ? 0.52 : 0.62,
    BasicNeckStyle.lotusPetal => isFront ? 0.52 : 0.62,
    BasicNeckStyle.matka => isFront ? 0.48 : 0.60,
    BasicNeckStyle.potClassic => isFront ? 0.50 : 0.62,
    BasicNeckStyle.potTearPoint => isFront ? 0.52 : 0.64,
    BasicNeckStyle.potDiamondDrop => isFront ? 0.50 : 0.62,
    BasicNeckStyle.potPointedBase => isFront ? 0.52 : 0.64,
    BasicNeckStyle.potBellTriangle => isFront ? 0.48 : 0.60,
    BasicNeckStyle.potDomeSquare => isFront ? 0.48 : 0.60,
    BasicNeckStyle.potScallopedBase => isFront ? 0.50 : 0.62,
    BasicNeckStyle.uDeep => isFront ? 0.56 : 0.67,
    BasicNeckStyle.wideU => isFront ? 0.48 : 0.62,
    BasicNeckStyle.scoop => isFront ? 0.53 : 0.66,
    _ => isFront ? 0.38 : 0.56,
  };
  return topY + h * ratio;
}

bool isHighStandCollar(CollarStyle c) =>
    c == CollarStyle.mandarinStand ||
    c == CollarStyle.nehruSplit ||
    c == CollarStyle.bandhgalaClosed ||
    c == CollarStyle.classicShirtPoint ||
    c == CollarStyle.cutawaySpreadShirt ||
    c == CollarStyle.peterPanRounded ||
    c == CollarStyle.highTurtleMock ||
    c == CollarStyle.queenAnneStand;

/// Builds a crisp, feminine, symmetrical blouse bodice outline path shaped by
/// **Body Family** + **Active Neckline** + **Active Collar**.
Path buildBodiceFlatPath(
  FlatBodiceBox b, {
  required BlouseFamily family,
  required BasicNeckStyle neckStyle,
  required bool isFront,
  CollarStyle collarStyle = CollarStyle.none,
}) {
  final cx = b.cx;
  final topY = b.topY;
  final shY = b.shoulderSlopeY;
  final armY = b.armY;
  final hemY = b.hemY;
  final shW = b.shW;
  final chestW = b.chestW;
  final waistW = b.waistW;
  final neckHW = neckHalfWidthFor(neckStyle, shW, collar: collarStyle);
  final neckBotY = neckBottomYFor(
    neckStyle,
    topY,
    hemY,
    isFront: isFront,
    collar: collarStyle,
  );
  final basqueDip = (family == BlouseFamily.corsetBustier ||
          family == BlouseFamily.sculptedSweetheartBustier)
      ? b.height * 0.08
      : 0.0;

  final path = Path();

  // Special neckline-overriding modern families
  if (family == BlouseFamily.tubeStrapless) {
    final tubeTop = topY + b.height * 0.25;
    path
      ..moveTo(cx - chestW * 0.94, tubeTop)
      ..quadraticBezierTo(cx, tubeTop + 4, cx + chestW * 0.94, tubeTop)
      ..lineTo(cx + waistW, hemY)
      ..quadraticBezierTo(cx, hemY + basqueDip, cx - waistW, hemY)
      ..close();
    return path;
  }
  if (family == BlouseFamily.offShoulderBardot) {
    final dropTop = topY + b.height * 0.20;
    path
      ..moveTo(cx - chestW * 1.02, dropTop)
      ..quadraticBezierTo(cx, dropTop + 3, cx + chestW * 1.02, dropTop)
      ..lineTo(cx + waistW, hemY)
      ..lineTo(cx - waistW, hemY)
      ..close();
    return path;
  }
  if (family == BlouseFamily.oneShoulderAsymmetric) {
    path
      ..moveTo(cx - shW * 0.88, shY)
      ..lineTo(cx - shW * 0.44, topY)
      ..quadraticBezierTo(cx + chestW * 0.25, armY - 6, cx + chestW * 0.98, armY)
      ..lineTo(cx + waistW, hemY)
      ..lineTo(cx - waistW, hemY)
      ..lineTo(cx - chestW, armY)
      ..quadraticBezierTo(cx - shW * 0.84, armY * 0.65 + shY * 0.35, cx - shW * 0.88, shY)
      ..close();
    return path;
  }
  if (family == BlouseFamily.halterCholi) {
    final nHW = shW * 0.30;
    path
      ..moveTo(cx - nHW, topY)
      ..lineTo(cx + nHW, topY)
      ..quadraticBezierTo(cx + chestW * 0.66, armY * 0.65 + topY * 0.35, cx + chestW, armY)
      ..lineTo(cx + waistW, hemY)
      ..lineTo(cx - waistW, hemY)
      ..lineTo(cx - chestW, armY)
      ..quadraticBezierTo(cx - chestW * 0.66, armY * 0.65 + topY * 0.35, cx - nHW, topY)
      ..close();
    return path;
  }

  // Standard tailored bodice: start left neck edge → trace neck → right shoulder → armhole → waist → left armhole
  path.moveTo(cx - neckHW, topY);
  traceNeckFlat(path, cx, topY, neckHW, neckBotY, neckStyle);
  path
    ..lineTo(cx + shW, shY)
    ..quadraticBezierTo(
      cx + shW * 0.88,
      armY * 0.62 + shY * 0.38,
      cx + chestW,
      armY,
    )
    ..lineTo(cx + waistW, hemY);
  if (basqueDip > 0.1) {
    path.quadraticBezierTo(cx, hemY + basqueDip, cx - waistW, hemY);
  } else {
    path.lineTo(cx - waistW, hemY);
  }
  path
    ..lineTo(cx - chestW, armY)
    ..quadraticBezierTo(
      cx - shW * 0.88,
      armY * 0.62 + shY * 0.38,
      cx - shW,
      shY,
    )
    ..close();
  return path;
}

/// Traces every single one of the **48 neckline shapes** left → center → right
/// cleanly so picker cards and `LIVE BLOUSE` always render identically.
void traceNeckFlat(
  Path p,
  double cx,
  double topY,
  double hw,
  double botY,
  BasicNeckStyle style,
) {
  final d = botY - topY;
  switch (style) {
    case BasicNeckStyle.vNeck || BasicNeckStyle.plungeV:
      p.lineTo(cx, botY);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.halterTaper:
      // Narrow high halter opening tapering downward in subtle inward curves
      p
        ..cubicTo(cx - hw * 0.90, topY + d * 0.42, cx - hw * 0.48, botY - d * 0.14, cx, botY)
        ..cubicTo(cx + hw * 0.48, botY - d * 0.14, cx + hw * 0.90, topY + d * 0.42, cx + hw, topY);
    case BasicNeckStyle.curvedV:
      p.cubicTo(
        cx - hw * 0.96,
        topY + d * 0.36,
        cx - hw * 0.58,
        topY + d * 0.78,
        cx,
        botY,
      );
      p.cubicTo(
        cx + hw * 0.58,
        topY + d * 0.78,
        cx + hw * 0.96,
        topY + d * 0.36,
        cx + hw,
        topY,
      );
    case BasicNeckStyle.square || BasicNeckStyle.wideSquare:
      p.lineTo(cx - hw, botY);
      p.lineTo(cx + hw, botY);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.roundSquare:
      final r = math.min(hw * 0.38, d * 0.28);
      p.lineTo(cx - hw, botY - r);
      p.cubicTo(cx - hw, botY - r * 0.20, cx - hw + r * 0.20, botY, cx - hw + r, botY);
      p.lineTo(cx + hw - r, botY);
      p.cubicTo(cx + hw - r * 0.20, botY, cx + hw, botY - r * 0.20, cx + hw, botY - r);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.trapezoid:
      p.lineTo(cx - hw * 0.56, botY);
      p.lineTo(cx + hw * 0.56, botY);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.sweetheart || BasicNeckStyle.deepSweetheart:
      final isDeep = style == BasicNeckStyle.deepSweetheart;
      final sideWallY = topY + d * (isDeep ? 0.62 : 0.60);
      final archLift = topY + d * (isDeep ? 0.44 : 0.46);
      final midDrop = topY + d * (isDeep ? 0.56 : 0.58);
      // Clean couture Sweetheart: straight shoulder walls → 2 crisp convex heart arcs → center point
      p
        ..lineTo(cx - hw, sideWallY)
        ..cubicTo(cx - hw * 0.72, archLift, cx - hw * 0.24, midDrop, cx, botY)
        ..cubicTo(cx + hw * 0.24, midDrop, cx + hw * 0.72, archLift, cx + hw, sideWallY)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.scallopedRound:
      // Uniform angle-spaced 5-lobe scallops around the full U-bowl (not flattened near walls!)
      const lobes = 5;
      for (var i = 0; i < lobes; i++) {
        final a0 = math.pi - (math.pi * i / lobes);
        final a1 = math.pi - (math.pi * (i + 1) / lobes);
        final am = (a0 + a1) * 0.5;
        final x1 = cx + hw * math.cos(a1);
        final y1 = topY + d * 0.90 * math.sin(a1);
        final xm = cx + hw * 1.07 * math.cos(am);
        final ym = topY + d * 1.08 * math.sin(am);
        p.quadraticBezierTo(xm, ym, x1, y1);
      }
    case BasicNeckStyle.scallopedSweetheart:
      // 4 crisp evenly-spaced lotus scallops stepping down both heart wings into center apex
      p
        ..lineTo(cx - hw, topY + d * 0.34)
        ..quadraticBezierTo(cx - hw * 1.08, topY + d * 0.52, cx - hw * 0.80, topY + d * 0.62)
        ..quadraticBezierTo(cx - hw * 0.72, topY + d * 0.86, cx - hw * 0.44, topY + d * 0.82)
        ..quadraticBezierTo(cx - hw * 0.24, botY + d * 0.04, cx, botY - d * 0.04)
        ..quadraticBezierTo(cx + hw * 0.24, botY + d * 0.04, cx + hw * 0.44, topY + d * 0.82)
        ..quadraticBezierTo(cx + hw * 0.72, topY + d * 0.86, cx + hw * 0.80, topY + d * 0.62)
        ..quadraticBezierTo(cx + hw * 1.08, topY + d * 0.52, cx + hw, topY + d * 0.34)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.pentagon:
      p.lineTo(cx - hw * 0.96, topY + d * 0.62);
      p.lineTo(cx, botY);
      p.lineTo(cx + hw * 0.96, topY + d * 0.62);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.hexagonDiamond:
      p.lineTo(cx - hw * 1.12, topY + d * 0.48);
      p.lineTo(cx - hw * 0.56, botY - d * 0.18);
      p.lineTo(cx, botY);
      p.lineTo(cx + hw * 0.56, botY - d * 0.18);
      p.lineTo(cx + hw * 1.12, topY + d * 0.48);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.kiteArch:
      // Bold outward kite shoulders sweeping inward in a concave Gothic ogee arch
      p.lineTo(cx - hw * 1.18, topY + d * 0.34);
      p.quadraticBezierTo(cx - hw * 0.42, topY + d * 0.56, cx, botY);
      p.quadraticBezierTo(cx + hw * 0.42, topY + d * 0.56, cx + hw * 1.18, topY + d * 0.34);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.glass:
      p.lineTo(cx - hw * 1.12, topY + d * 0.56);
      p.lineTo(cx - hw * 0.58, botY);
      p.lineTo(cx + hw * 0.58, botY);
      p.lineTo(cx + hw * 1.12, topY + d * 0.56);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.pan:
      // TailorTrix Pan Shape Neck: smooth rounded bowl converging into delicate betel-leaf tip
      p
        ..cubicTo(
          cx - hw * 1.14,
          topY + d * 0.46,
          cx - hw * 0.64,
          topY + d * 0.84,
          cx,
          botY,
        )
        ..cubicTo(
          cx + hw * 0.64,
          topY + d * 0.84,
          cx + hw * 1.14,
          topY + d * 0.46,
          cx + hw,
          topY,
        );
    case BasicNeckStyle.doublePaan:
      // Classic two-tier pinched double betel-leaf
      p
        ..cubicTo(cx - hw * 1.18, topY + d * 0.24, cx - hw * 0.96, topY + d * 0.44, cx - hw * 0.72, topY + d * 0.50)
        ..cubicTo(cx - hw * 1.16, topY + d * 0.68, cx - hw * 0.68, topY + d * 0.90, cx, botY)
        ..cubicTo(cx + hw * 0.68, topY + d * 0.90, cx + hw * 1.16, topY + d * 0.68, cx + hw * 0.72, topY + d * 0.50)
        ..cubicTo(cx + hw * 0.96, topY + d * 0.44, cx + hw * 1.18, topY + d * 0.24, cx + hw, topY);
    case BasicNeckStyle.lotusPetal:
      p
        ..cubicTo(cx - hw * 0.92, topY + d * 0.16, cx - hw * 1.24, topY + d * 0.64, cx - hw * 0.44, topY + d * 0.80)
        ..quadraticBezierTo(cx - hw * 0.18, botY - d * 0.08, cx, botY)
        ..quadraticBezierTo(cx + hw * 0.18, botY - d * 0.08, cx + hw * 0.44, topY + d * 0.80)
        ..cubicTo(cx + hw * 1.24, topY + d * 0.64, cx + hw * 0.92, topY + d * 0.16, cx + hw, topY);
    case BasicNeckStyle.matka:
      // TailorTrix Matka Shape Neck: classic pinched collar flaring into wide rounded pot belly
      p
        ..cubicTo(cx - hw * 0.74, topY + d * 0.22, cx - hw * 0.66, topY + d * 0.30, cx - hw * 1.00, topY + d * 0.46)
        ..cubicTo(cx - hw * 1.44, topY + d * 0.68, cx - hw * 1.18, botY, cx, botY)
        ..cubicTo(cx + hw * 1.18, botY, cx + hw * 1.44, topY + d * 0.68, cx + hw * 1.00, topY + d * 0.46)
        ..cubicTo(cx + hw * 0.66, topY + d * 0.30, cx + hw * 0.74, topY + d * 0.22, cx + hw, topY);
    case BasicNeckStyle.potClassic:
      // Upright structured traditional pitcher with narrower neck pinch & flatter seated base
      p
        ..cubicTo(cx - hw * 0.64, topY + d * 0.26, cx - hw * 0.58, topY + d * 0.36, cx - hw * 1.12, topY + d * 0.58)
        ..cubicTo(cx - hw * 1.38, topY + d * 0.78, cx - hw * 0.96, botY, cx - hw * 0.44, botY)
        ..lineTo(cx + hw * 0.44, botY)
        ..cubicTo(cx + hw * 0.96, botY, cx + hw * 1.38, topY + d * 0.78, cx + hw * 1.12, topY + d * 0.58)
        ..cubicTo(cx + hw * 0.58, topY + d * 0.36, cx + hw * 0.64, topY + d * 0.26, cx + hw, topY);
    case BasicNeckStyle.potTearPoint:
      p
        ..cubicTo(cx - hw * 0.48, topY + d * 0.24, cx - hw * 1.36, topY + d * 0.56, cx - hw * 0.56, topY + d * 0.84)
        ..quadraticBezierTo(cx - hw * 0.24, topY + d * 0.94, cx, botY)
        ..quadraticBezierTo(cx + hw * 0.24, topY + d * 0.94, cx + hw * 0.56, topY + d * 0.84)
        ..cubicTo(cx + hw * 1.36, topY + d * 0.56, cx + hw * 0.48, topY + d * 0.24, cx + hw, topY);
    case BasicNeckStyle.potDiamondDrop:
      p
        ..lineTo(cx - hw * 0.60, topY + d * 0.26)
        ..lineTo(cx - hw * 1.28, topY + d * 0.62)
        ..lineTo(cx, botY)
        ..lineTo(cx + hw * 1.28, topY + d * 0.62)
        ..lineTo(cx + hw * 0.60, topY + d * 0.26)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.potPointedBase:
      p
        ..cubicTo(cx - hw * 0.62, topY + d * 0.22, cx - hw * 1.42, topY + d * 0.66, cx - hw * 0.48, botY - d * 0.10)
        ..quadraticBezierTo(cx - hw * 0.16, botY - d * 0.02, cx, botY)
        ..quadraticBezierTo(cx + hw * 0.16, botY - d * 0.02, cx + hw * 0.48, botY - d * 0.10)
        ..cubicTo(cx + hw * 1.42, topY + d * 0.66, cx + hw * 0.62, topY + d * 0.22, cx + hw, topY);
    case BasicNeckStyle.potBellTriangle:
      p
        ..cubicTo(cx - hw * 0.58, topY + d * 0.24, cx - hw * 1.00, topY + d * 0.64, cx - hw * 1.32, botY - d * 0.12)
        ..lineTo(cx - hw * 0.78, botY)
        ..lineTo(cx + hw * 0.78, botY)
        ..lineTo(cx + hw * 1.32, botY - d * 0.12)
        ..cubicTo(cx + hw * 1.00, topY + d * 0.64, cx + hw * 0.58, topY + d * 0.24, cx + hw, topY);
    case BasicNeckStyle.potDomeSquare:
      p
        ..cubicTo(cx - hw * 0.54, topY + d * 0.20, cx - hw * 1.24, topY + d * 0.44, cx - hw * 1.16, botY - d * 0.12)
        ..lineTo(cx - hw * 0.90, botY)
        ..lineTo(cx + hw * 0.90, botY)
        ..lineTo(cx + hw * 1.16, botY - d * 0.12)
        ..cubicTo(cx + hw * 1.24, topY + d * 0.44, cx + hw * 0.54, topY + d * 0.20, cx + hw, topY);
    case BasicNeckStyle.potScallopedBase:
      p
        ..cubicTo(cx - hw * 0.62, topY + d * 0.20, cx - hw * 1.36, topY + d * 0.62, cx - hw * 0.72, botY - d * 0.12)
        ..quadraticBezierTo(cx - hw * 0.42, botY + d * 0.08, cx - hw * 0.24, botY - d * 0.10)
        ..quadraticBezierTo(cx, botY + d * 0.08, cx + hw * 0.24, botY - d * 0.10)
        ..quadraticBezierTo(cx + hw * 0.42, botY + d * 0.08, cx + hw * 0.72, botY - d * 0.12)
        ..cubicTo(cx + hw * 1.36, topY + d * 0.62, cx + hw * 0.62, topY + d * 0.20, cx + hw, topY);
    case BasicNeckStyle.keyhole:
      // Classic almond/teardrop keyhole hanging cleanly from a buttoned collar bridge
      final bridgeY = topY + d * 0.20;
      p
        ..quadraticBezierTo(cx - hw * 0.52, bridgeY, cx - hw * 0.10, bridgeY + d * 0.04)
        ..cubicTo(cx - hw * 0.88, topY + d * 0.54, cx - hw * 0.68, botY, cx, botY)
        ..cubicTo(cx + hw * 0.68, botY, cx + hw * 0.88, topY + d * 0.54, cx + hw * 0.10, bridgeY + d * 0.04)
        ..quadraticBezierTo(cx + hw * 0.52, bridgeY, cx + hw, topY);
    case BasicNeckStyle.keyholeRound:
      // True circular moon window hanging below a crisp closed neck collar bridge (never oval!)
      final bridgeY = topY + d * 0.22;
      final r = math.min(hw * 0.52, (botY - bridgeY) * 0.46);
      final cy = botY - r;
      final circleTopY = cy - r;
      final pinchX = math.max(hw * 0.08, r * 0.14);
      final dxTop = math.sqrt(math.max(0.0, r * r - (r * 0.96) * (r * 0.96)));
      p
        ..quadraticBezierTo(cx - hw * 0.48, bridgeY, cx - pinchX, bridgeY)
        ..lineTo(cx - dxTop, circleTopY + r * 0.04)
        ..arcToPoint(
          Offset(cx + dxTop, circleTopY + r * 0.04),
          radius: Radius.circular(r),
          clockwise: false,
          largeArc: true,
        )
        ..lineTo(cx + pinchX, bridgeY)
        ..quadraticBezierTo(cx + hw * 0.48, bridgeY, cx + hw, topY);
    case BasicNeckStyle.invertedV:
      p
        ..lineTo(cx - hw * 0.52, botY)
        ..lineTo(cx, topY + d * 0.58)
        ..lineTo(cx + hw * 0.52, botY)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.threePointCurve:
      // Smooth curved 3-point crown-like dip with rounded shoulder wings
      p
        ..quadraticBezierTo(cx - hw * 1.12, topY + d * 0.36, cx - hw * 0.86, topY + d * 0.56)
        ..quadraticBezierTo(cx - hw * 0.62, botY - d * 0.06, cx - hw * 0.30, topY + d * 0.82)
        ..quadraticBezierTo(cx, botY + d * 0.06, cx + hw * 0.30, topY + d * 0.82)
        ..quadraticBezierTo(cx + hw * 0.62, botY - d * 0.06, cx + hw * 0.86, topY + d * 0.56)
        ..quadraticBezierTo(cx + hw * 1.12, topY + d * 0.36, cx + hw, topY);
    case BasicNeckStyle.queenAnneFramed:
      // Regal framed architectural collar dropping into a crisp squared-base V-frame
      p
        ..lineTo(cx - hw * 1.12, topY + d * 0.28)
        ..lineTo(cx - hw * 1.12, topY + d * 0.56)
        ..lineTo(cx - hw * 0.44, botY)
        ..lineTo(cx + hw * 0.44, botY)
        ..lineTo(cx + hw * 1.12, topY + d * 0.56)
        ..lineTo(cx + hw * 1.12, topY + d * 0.28)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.templeGopuram:
      // Crisp symmetric Dravidian stepped temple spire
      p
        ..lineTo(cx - hw, topY + d * 0.36)
        ..lineTo(cx - hw * 0.72, topY + d * 0.36)
        ..lineTo(cx - hw * 0.72, topY + d * 0.58)
        ..lineTo(cx - hw * 0.42, topY + d * 0.58)
        ..lineTo(cx - hw * 0.42, topY + d * 0.80)
        ..lineTo(cx, botY)
        ..lineTo(cx + hw * 0.42, topY + d * 0.80)
        ..lineTo(cx + hw * 0.42, topY + d * 0.58)
        ..lineTo(cx + hw * 0.72, topY + d * 0.58)
        ..lineTo(cx + hw * 0.72, topY + d * 0.36)
        ..lineTo(cx + hw, topY + d * 0.36)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.boat:
      p.cubicTo(
        cx - hw * 0.82,
        botY,
        cx - hw * 0.36,
        botY,
        cx,
        botY,
      );
      p.cubicTo(
        cx + hw * 0.36,
        botY,
        cx + hw * 0.82,
        botY,
        cx + hw,
        topY,
      );
    case BasicNeckStyle.asymmetricDiagonal:
      p.lineTo(cx - hw * 0.86, botY - d * 0.06);
      p.cubicTo(
        cx - hw * 0.38,
        botY + d * 0.04,
        cx + hw * 0.36,
        topY + d * 0.44,
        cx + hw,
        topY + d * 0.06,
      );
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.offShoulderStraight:
      p.lineTo(cx - hw * 0.94, botY - d * 0.10);
      p.quadraticBezierTo(cx, botY + d * 0.10, cx + hw * 0.94, botY - d * 0.10);
      p.lineTo(cx + hw, topY);
    case BasicNeckStyle.crownScallop:
      p
        ..lineTo(cx - hw * 0.96, topY + d * 0.52)
        ..quadraticBezierTo(cx - hw * 0.80, topY + d * 0.88, cx - hw * 0.48, topY + d * 0.72)
        ..quadraticBezierTo(cx - hw * 0.28, botY + d * 0.04, cx, botY - d * 0.02)
        ..quadraticBezierTo(cx + hw * 0.28, botY + d * 0.04, cx + hw * 0.48, topY + d * 0.72)
        ..quadraticBezierTo(cx + hw * 0.80, topY + d * 0.88, cx + hw * 0.96, topY + d * 0.52)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.ribbonPinch:
      p.cubicTo(
        cx - hw * 1.00,
        topY + d * 0.44,
        cx - hw * 0.62,
        topY + d * 0.54,
        cx - hw * 0.16,
        topY + d * 0.60,
      );
      p.lineTo(cx, botY);
      p.lineTo(cx + hw * 0.16, topY + d * 0.60);
      p.cubicTo(
        cx + hw * 0.62,
        topY + d * 0.54,
        cx + hw * 1.00,
        topY + d * 0.44,
        cx + hw,
        topY,
      );
    case BasicNeckStyle.crescentSplit:
      p.cubicTo(cx - hw, topY + d * 0.82, cx - hw * 0.3, botY, cx, botY);
      p.cubicTo(cx + hw * 0.3, botY, cx + hw, topY + d * 0.82, cx + hw, topY);
    case BasicNeckStyle.origamiVFold:
      p
        ..lineTo(cx - hw * 0.76, topY + d * 0.28)
        ..lineTo(cx - hw * 0.44, topY + d * 0.72)
        ..lineTo(cx, botY)
        ..lineTo(cx + hw * 0.44, topY + d * 0.72)
        ..lineTo(cx + hw * 0.76, topY + d * 0.28)
        ..lineTo(cx + hw, topY);
    case BasicNeckStyle.cowlDraped:
      p.cubicTo(cx - hw * 0.90, topY + d * 0.96, cx + hw * 0.90, topY + d * 0.96, cx + hw, topY);
    case BasicNeckStyle.uDeep || BasicNeckStyle.wideU || BasicNeckStyle.scoop:
      p.cubicTo(cx - hw * 1.02, topY + d * 1.08, cx + hw * 1.02, topY + d * 1.08, cx + hw, topY);
    default: // round, boat, close, jewelCrew, chokerHighBand
      p.cubicTo(
        cx - hw * 0.96,
        topY + d * 0.98,
        cx + hw * 0.96,
        topY + d * 0.98,
        cx + hw,
        topY,
      );
  }
}

/// Paints crisp TailorTrix-style internal construction seams for ALL **27**
/// [BlouseFamily] variations inside the clipped bodice path!
void paintBodyConstructionFlat(
  Canvas canvas,
  FlatBodiceBox b, {
  required BlouseFamily family,
  required BlouseOpening opening,
  required bool hasPatti,
  required bool isFront,
}) {
  final cx = b.cx;
  final topY = b.topY;
  final shY = b.shoulderSlopeY;
  final armY = b.armY;
  final bustY = b.bustY;
  final pattiY = b.pattiY;
  final hemY = b.hemY;
  final shW = b.shW;
  final chestW = b.chestW;
  final waistW = b.waistW;
  final sPaint = FlatKitPalette.seamLine(width: 1.15);
  final beltPaint = FlatKitPalette.seamLine(width: 1.35, color: FlatKitPalette.ink);

  if (!isFront) {
    // Back construction details specific to family
    if (family == BlouseFamily.corsetBustier || family == BlouseFamily.splitBackCorsetCholi) {
      for (final xF in const [-0.62, -0.32, 0.32, 0.62]) {
        canvas.drawLine(Offset(cx + waistW * xF, topY), Offset(cx + waistW * xF, hemY), sPaint);
      }
      // Lacing grommet eye ticks down center back
      for (var i = 0; i < 4; i++) {
        final y = topY + (hemY - topY) * (0.38 + i * 0.14);
        canvas.drawLine(Offset(cx - 5, y), Offset(cx + 5, y), sPaint);
      }
    } else if (family == BlouseFamily.tieBackCholi) {
      canvas.drawLine(Offset(cx - waistW, hemY - 12), Offset(cx + waistW, hemY - 12), beltPaint);
    } else if (family == BlouseFamily.keralaPlain) {
      canvas.drawRect(
        Rect.fromLTRB(cx - waistW - 4, hemY - 7, cx + waistW + 4, hemY),
        FlatKitPalette.fill(FlatKitPalette.featureGold.withValues(alpha: 0.72)),
      );
      canvas.drawLine(Offset(cx - waistW, hemY - 7), Offset(cx + waistW, hemY - 7), FlatKitPalette.outline(width: 0.9, color: FlatKitPalette.goldStroke));
    } else {
      // Clean twin back darts
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(
          Offset(cx + s * waistW * 0.45, hemY),
          Offset(cx + s * waistW * 0.45, (armY + hemY) * 0.56),
          sPaint,
        );
      }
    }
    return;
  }

  // FRONT CONSTRUCTION — EVERY ONE OF 27 FAMILIES CLEARLY DISTINCT!
  switch (family) {
    case BlouseFamily.princess || BlouseFamily.paddedBraCut:
      for (final s in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(cx + s * chestW * 0.88, armY - 4)
          ..cubicTo(
            cx + s * waistW * 0.52,
            bustY - 2,
            cx + s * waistW * 0.46,
            bustY + 14,
            cx + s * waistW * 0.48,
            hemY,
          );
        canvas.drawPath(p, sPaint);
      }
      if (family == BlouseFamily.paddedBraCut) {
        for (final s in const [-1.0, 1.0]) {
          canvas.drawCircle(
            Offset(cx + s * waistW * 0.42, bustY - 1),
            waistW * 0.28,
            FlatKitPalette.seamLine(width: 0.85, color: FlatKitPalette.ink.withValues(alpha: 0.45)),
          );
        }
      }
      if (hasPatti) _drawPattiBeltLine(canvas, b, beltPaint);

    case BlouseFamily.shoulderPrincess:
      for (final s in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(cx + s * shW * 0.72, shY)
          ..quadraticBezierTo(cx + s * waistW * 0.44, bustY, cx + s * waistW * 0.48, hemY);
        canvas.drawPath(p, sPaint);
      }

    case BlouseFamily.lotusPanelPrincess:
      for (final s in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(cx + s * chestW * 0.88, armY - 4)
          ..quadraticBezierTo(cx + s * waistW * 0.44, bustY, cx + s * waistW * 0.50, hemY);
        canvas.drawPath(p, sPaint);
        final lotus = Path()
          ..moveTo(cx + s * waistW * 0.14, hemY - 2)
          ..quadraticBezierTo(cx + s * waistW * 0.34, bustY + 8, cx + s * waistW * 0.48, hemY - 1);
        canvas.drawPath(lotus, beltPaint);
      }

    case BlouseFamily.katori:
      for (final s in const [-1.0, 1.0]) {
        final cup = Path()
          ..moveTo(cx + s * waistW * 0.04, pattiY - 4)
          ..cubicTo(cx + s * waistW * 0.62, pattiY - 16, cx + s * waistW * 0.66, armY - 2, cx + s * shW * 0.56, topY + 6);
        canvas.drawPath(cup, beltPaint);
        canvas.drawLine(Offset(cx + s * waistW * 0.32, pattiY - 8), Offset(cx + s * waistW * 0.36, bustY + 2), sPaint);
      }
      _drawPattiBeltLine(canvas, b, beltPaint);

    case BlouseFamily.doubleKatori || BlouseFamily.doubleYokeKatori:
      if (family == BlouseFamily.doubleYokeKatori) {
        final yokeY = topY + b.height * 0.28;
        canvas.drawRect(
          Rect.fromLTRB(cx - chestW, topY, cx + chestW, yokeY),
          FlatKitPalette.fill(FlatKitPalette.featureRose),
        );
        canvas.drawLine(Offset(cx - chestW, yokeY), Offset(cx + chestW, yokeY), beltPaint);
      }
      for (final s in const [-1.0, 1.0]) {
        // Outer Katori cradle arc
        final cup = Path()
          ..moveTo(cx, pattiY - 4)
          ..cubicTo(cx + s * waistW * 0.62, pattiY - 16, cx + s * waistW * 0.66, armY - 2, cx + s * shW * 0.56, topY + 8);
        canvas.drawPath(cup, beltPaint);
        // Horizontal bust equator split curve (unique to Double Katori!)
        final eq = Path()
          ..moveTo(cx, bustY + 2)
          ..quadraticBezierTo(cx + s * waistW * 0.30, bustY + 7, cx + s * waistW * 0.54, bustY);
        canvas.drawPath(eq, beltPaint);
      }
      _drawPattiBeltLine(canvas, b, beltPaint);

    case BlouseFamily.sabyasachi || BlouseFamily.asymmetricPleatedSabyasachi:
      final beltY = hemY - b.height * 0.28;
      canvas.drawRect(
        Rect.fromLTRB(cx - waistW - 3, beltY, cx + waistW + 3, hemY),
        FlatKitPalette.fill(FlatKitPalette.featureBlue),
      );
      canvas.drawLine(Offset(cx - waistW - 3, beltY), Offset(cx + waistW + 3, beltY), beltPaint);
      for (final s in const [-1.0, 1.0]) {
        final p = Path()
          ..moveTo(cx + s * chestW * 0.88, armY - 2)
          ..quadraticBezierTo(cx + s * waistW * 0.45, bustY, cx + s * waistW * 0.48, beltY);
        canvas.drawPath(p, sPaint);
      }
      if (family == BlouseFamily.asymmetricPleatedSabyasachi) {
        for (var i = 0; i < 4; i++) {
          canvas.drawLine(
            Offset(cx - shW * 0.65 + i * 5, topY + 6),
            Offset(cx + waistW * 0.12 + i * 6, beltY),
            sPaint,
          );
        }
      }

    case BlouseFamily.triPanelBustier:
      for (final xF in const [-0.62, -0.26, 0.26, 0.62]) {
        canvas.drawLine(Offset(cx + waistW * xF, armY - 8), Offset(cx + waistW * xF, hemY), beltPaint);
      }
      canvas.drawLine(Offset(cx - chestW, armY), Offset(cx + chestW, armY), sPaint);

    case BlouseFamily.corsetBustier || BlouseFamily.sculptedSweetheartBustier || BlouseFamily.splitBackCorsetCholi:
      for (final xF in const [-0.66, -0.34, 0.0, 0.34, 0.66]) {
        canvas.drawLine(
          Offset(cx + chestW * xF * 0.96, topY + b.height * 0.22),
          Offset(cx + waistW * xF, hemY + (xF == 0 ? b.height * 0.06 : 0)),
          beltPaint,
        );
      }
      // Subtle sculpted bust arc cradle
      for (final s in const [-1.0, 1.0]) {
        canvas.drawArc(
          Rect.fromCenter(center: Offset(cx + s * waistW * 0.38, bustY), width: waistW * 0.64, height: b.height * 0.28),
          0.1,
          math.pi - 0.2,
          false,
          beltPaint,
        );
      }

    case BlouseFamily.angrakhaWrap:
      canvas.drawPath(
        Path()
          ..moveTo(cx - shW * 0.44, topY)
          ..quadraticBezierTo(cx + waistW * 0.18, bustY, cx + waistW * 0.56, hemY),
        beltPaint,
      );
      canvas.drawPath(
        Path()
          ..moveTo(cx + shW * 0.44, topY)
          ..lineTo(cx - waistW * 0.22, bustY + 6),
        sPaint,
      );
      // Small bow tie mark at right waist overlap
      canvas.drawCircle(Offset(cx + waistW * 0.56, hemY - 12), 2.5, FlatKitPalette.outline(width: 1.0));
      canvas.drawLine(Offset(cx + waistW * 0.56, hemY - 12), Offset(cx + waistW * 0.72, hemY - 4), sPaint);
      canvas.drawLine(Offset(cx + waistW * 0.56, hemY - 12), Offset(cx + waistW * 0.66, hemY + 2), sPaint);

    case BlouseFamily.madrasiBelt:
      final wideBeltY = hemY - b.height * 0.30;
      canvas.drawRect(
        Rect.fromLTRB(cx - waistW - 2, wideBeltY, cx + waistW + 2, hemY),
        FlatKitPalette.fill(FlatKitPalette.featureGold.withValues(alpha: 0.42)),
      );
      _drawClassicThreeDarts(canvas, b, beltY: wideBeltY, paint: sPaint);
      canvas.drawLine(Offset(cx - waistW - 2, wideBeltY), Offset(cx + waistW + 2, wideBeltY), beltPaint);

    case BlouseFamily.keralaPlain:
      canvas.drawRect(
        Rect.fromLTRB(cx - waistW - 2, hemY - 8, cx + waistW + 2, hemY),
        FlatKitPalette.fill(FlatKitPalette.featureGold.withValues(alpha: 0.72)),
      );
      _drawClassicThreeDarts(canvas, b, beltY: hemY - 8, paint: sPaint);

    case BlouseFamily.crossCutThreeDart:
      _drawClassicThreeDarts(canvas, b, beltY: hasPatti ? pattiY : hemY, paint: sPaint);
      // Crisp faint 45° bias cue line
      final biasPaint = FlatKitPalette.seamLine(width: 0.8, color: FlatKitPalette.netStroke);
      canvas.drawLine(Offset(cx - chestW * 0.8, hemY - 6), Offset(cx + chestW * 0.7, topY + 8), biasPaint);
      if (hasPatti) _drawPattiBeltLine(canvas, b, beltPaint);

    case BlouseFamily.fourDart || BlouseFamily.straightCutFourDart:
      _drawClassicThreeDarts(canvas, b, beltY: hasPatti ? pattiY : hemY, paint: sPaint);
      for (final s in const [-1.0, 1.0]) {
        // 4th upper-armhole diagonal dart
        canvas.drawLine(
          Offset(cx + s * waistW * 0.90, bustY - 4),
          Offset(cx + s * waistW * 0.56, bustY + 2),
          beltPaint,
        );
      }
      if (hasPatti) _drawPattiBeltLine(canvas, b, beltPaint);

    case BlouseFamily.tubeStrapless:
      for (final xF in const [-0.52, 0.0, 0.52]) {
        canvas.drawLine(Offset(cx + waistW * xF, topY + b.height * 0.28), Offset(cx + waistW * xF, hemY), sPaint);
      }

    case BlouseFamily.longlineJacket:
      canvas.drawLine(Offset(cx, topY), Offset(cx, hemY), beltPaint);
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(Offset(cx + s * waistW * 0.16, topY), Offset(cx + s * waistW * 0.16, hemY), sPaint);
        canvas.drawLine(Offset(cx + s * waistW * 0.54, bustY - 6), Offset(cx + s * waistW * 0.54, hemY - 4), sPaint);
      }

    case BlouseFamily.peplum:
      for (final s in const [-1.0, 1.0]) {
        canvas.drawLine(Offset(cx + s * waistW * 0.44, hemY), Offset(cx + s * waistW * 0.44, bustY - 4), sPaint);
      }
      canvas.drawLine(Offset(cx - waistW, hemY), Offset(cx + waistW, hemY), beltPaint);

    default: // threeDart, tieBackCholi, halterCholi, offShoulderBardot, oneShoulderAsymmetric
      _drawClassicThreeDarts(canvas, b, beltY: hasPatti ? pattiY : hemY, paint: sPaint);
      if (hasPatti &&
          family != BlouseFamily.tieBackCholi &&
          family != BlouseFamily.halterCholi &&
          family != BlouseFamily.offShoulderBardot &&
          family != BlouseFamily.oneShoulderAsymmetric) {
        _drawPattiBeltLine(canvas, b, beltPaint);
      }
  }

  // Front placket / hook line when Front Open (matches TailorTrix reference!)
  if (isFront &&
      opening == BlouseOpening.frontOpen &&
      family != BlouseFamily.angrakhaWrap &&
      family != BlouseFamily.oneShoulderAsymmetric &&
      family != BlouseFamily.tubeStrapless) {
    canvas.drawLine(Offset(cx, topY + b.height * 0.2), Offset(cx, hemY), beltPaint);
  }
}

void _drawPattiBeltLine(Canvas canvas, FlatBodiceBox b, Paint paint) {
  final p = Path()
    ..moveTo(b.cx - b.waistW - 2, b.pattiY)
    ..quadraticBezierTo(b.cx, b.pattiY + 6, b.cx + b.waistW + 2, b.pattiY);
  canvas.drawPath(p, paint);
}

void _drawClassicThreeDarts(
  Canvas canvas,
  FlatBodiceBox b, {
  required double beltY,
  required Paint paint,
}) {
  final cx = b.cx;
  final w = b.waistW;
  for (final s in const [-1.0, 1.0]) {
    // 1. TailorTrix continuous under-bust contour arc wrapping center -> side
    final arc = Path()
      ..moveTo(cx, beltY - 1)
      ..quadraticBezierTo(cx + s * w * 0.48, beltY + 3, cx + s * b.chestW * 0.88, b.bustY + 3);
    canvas.drawPath(arc, FlatKitPalette.seamLine(width: 1.05, color: FlatKitPalette.ink));
    // 2. Clean center-front horizontal bust dart tick
    canvas.drawLine(Offset(cx, b.bustY + 1), Offset(cx + s * w * 0.30, b.bustY + 1), paint);
    // 3. Clean upper armhole diagonal dart
    canvas.drawLine(Offset(cx + s * b.chestW * 0.90, b.armY + 1), Offset(cx + s * w * 0.56, b.bustY - 1), paint);
  }
}

/// Paints ANY of the **18 Collar styles** cleanly resting on the bodice neck edge.
void paintCollarFlat(
  Canvas canvas, {
  required double cx,
  required double topY,
  required double shW,
  required double neckHW,
  required CollarStyle style,
}) {
  if (style == CollarStyle.none) return;
  final fill = FlatKitPalette.fill(FlatKitPalette.featureBlue);
  final outline = FlatKitPalette.outline(width: 1.45);
  final seam = FlatKitPalette.seamLine(width: 0.95);

  switch (style) {
    case CollarStyle.mandarinStand || CollarStyle.nehruSplit || CollarStyle.bandhgalaClosed:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final bandH = switch (style) {
        CollarStyle.mandarinStand => 9.0 * unit,
        CollarStyle.nehruSplit => 11.2 * unit,
        _ => 13.0 * unit,
      };
      final botEdgeY = topY + 2.5 * unit;
      final topEdgeY = botEdgeY - bandH;
      final colW = neckHW * 1.03;

      if (style == CollarStyle.nehruSplit) {
        // Structured Nehru collar with crisp open front V-notch split
        final gap = 2.6 * unit;
        for (final s in const [-1.0, 1.0]) {
          final half = Path()
            ..moveTo(cx + s * gap * 0.45, botEdgeY)
            ..lineTo(cx + s * colW, botEdgeY - 1.2 * unit)
            ..lineTo(cx + s * colW * 0.96, topEdgeY + 0.8 * unit)
            ..quadraticBezierTo(cx + s * colW * 0.92, topEdgeY, cx + s * colW * 0.78, topEdgeY)
            ..lineTo(cx + s * gap * 1.25, topEdgeY + 0.4 * unit)
            ..quadraticBezierTo(cx + s * gap * 0.55, topEdgeY + 2.4 * unit, cx + s * gap * 0.45, botEdgeY)
            ..close();
          canvas.drawPath(half, fill);
          canvas.drawPath(half, outline);
        }
        // Subtle front placket continuation
        canvas.drawLine(Offset(cx, botEdgeY), Offset(cx, botEdgeY + 12 * unit), seam);
      } else if (style == CollarStyle.bandhgalaClosed) {
        // Tall royal closed Bandhgala stand with rounded overlapping button tab
        final band = Path()
          ..moveTo(cx - colW, botEdgeY - 1.0 * unit)
          ..lineTo(cx - colW * 0.96, topEdgeY + 1.0 * unit)
          ..quadraticBezierTo(cx, topEdgeY - 1.5 * unit, cx + colW * 0.96, topEdgeY + 1.0 * unit)
          ..lineTo(cx + colW, botEdgeY - 1.0 * unit)
          ..quadraticBezierTo(cx, botEdgeY + 2.8 * unit, cx - colW, botEdgeY - 1.0 * unit)
          ..close();
        canvas.drawPath(band, fill);
        canvas.drawPath(band, outline);
        // Subtle horizontal top-stitch
        canvas.drawLine(
          Offset(cx - colW * 0.88, (topEdgeY + botEdgeY) * 0.5),
          Offset(cx + colW * 0.88, (topEdgeY + botEdgeY) * 0.5),
          FlatKitPalette.seamLine(width: 0.70 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.52)),
        );
        // Overlap button tab + twin tiny buttons
        final tab = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, (topEdgeY + botEdgeY) * 0.52), width: 6.2 * unit, height: bandH * 0.96),
          Radius.circular(2.2 * unit),
        );
        canvas.drawRRect(tab, fill);
        canvas.drawRRect(tab, FlatKitPalette.outline(width: 1.05));
        FlatKitPalette.drawButtonDot(canvas, Offset(cx, topEdgeY + bandH * 0.34), 1.45 * unit);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx, topEdgeY + bandH * 0.72), 1.45 * unit);
      } else {
        // Clean Mandarin / Chinese stand collar: rounded kissing front corners
        final gap = 0.9 * unit;
        for (final s in const [-1.0, 1.0]) {
          final half = Path()
            ..moveTo(cx + s * gap, botEdgeY)
            ..lineTo(cx + s * colW, botEdgeY - 1.0 * unit)
            ..lineTo(cx + s * colW * 0.96, topEdgeY + 1.0 * unit)
            ..quadraticBezierTo(cx + s * colW * 0.92, topEdgeY, cx + s * colW * 0.80, topEdgeY)
            ..lineTo(cx + s * (gap + 2.4 * unit), topEdgeY)
            ..quadraticBezierTo(cx + s * gap, topEdgeY + 0.6 * unit, cx + s * gap, topEdgeY + 3.0 * unit)
            ..close();
          canvas.drawPath(half, fill);
          canvas.drawPath(half, outline);
        }
      }

    case CollarStyle.highTurtleMock:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final bh = 16.5 * unit;
      final bw = neckHW * 1.98;
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, topY - bh * 0.42), width: bw, height: bh),
        Radius.circular(3.0 * unit),
      );
      canvas.drawRRect(r, fill);
      canvas.drawRRect(r, outline);
      // Folded roll-neck crease line + subtle knit vertical ribs
      final midY = topY - bh * 0.42;
      canvas.drawLine(Offset(cx - bw * 0.48, midY), Offset(cx + bw * 0.48, midY), seam);
      final ribPaint = FlatKitPalette.seamLine(
        width: 0.65 * unit,
        color: FlatKitPalette.seam.withValues(alpha: 0.38),
      );
      for (final f in const [-0.30, -0.15, 0.0, 0.15, 0.30]) {
        canvas.drawLine(
          Offset(cx + bw * f, midY - bh * 0.40),
          Offset(cx + bw * f, midY + bh * 0.40),
          ribPaint,
        );
      }

    case CollarStyle.classicShirtPoint || CollarStyle.cutawaySpreadShirt:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final isCutaway = style == CollarStyle.cutawaySpreadShirt;
      final standH = 7.2 * unit;
      // Inner structured collar stand peeking behind the shirt fall
      final stand = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, topY - standH * 0.38), width: neckHW * 2.02, height: standH),
        Radius.circular(2.2 * unit),
      );
      canvas.drawRRect(stand, FlatKitPalette.fill(FlatKitPalette.paper));
      canvas.drawRRect(stand, outline);
      // Crisp shirt fall wings (classic narrow point vs dramatic cutaway wide spread)
      final tipX = isCutaway ? neckHW * 1.66 : neckHW * 1.32;
      final tipY = topY + (isCutaway ? 11.2 : 13.8) * unit;
      final innerX = neckHW * (isCutaway ? 0.56 : 0.28);
      for (final s in const [-1.0, 1.0]) {
        final wing = Path()
          ..moveTo(cx + s * 1.2 * unit, topY + 2.5 * unit)
          ..lineTo(cx + s * neckHW * 1.04, topY - standH * 0.85)
          ..lineTo(cx + s * tipX, tipY)
          ..lineTo(cx + s * innerX, topY + 9.2 * unit)
          ..close();
        canvas.drawPath(wing, fill);
        canvas.drawPath(wing, outline);
      }
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, topY + 1.5 * unit), 1.45 * unit);

    case CollarStyle.peterPanRounded || CollarStyle.scallopedFlat:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final isScallop = style == CollarStyle.scallopedFlat;
      for (final s in const [-1.0, 1.0]) {
        final lobe = Path()..moveTo(cx + s * 0.8 * unit, topY + 4.5 * unit);
        if (isScallop) {
          // Crisp continuous 3-petal scalloped outer perimeter (no floating dots!)
          lobe
            ..quadraticBezierTo(cx + s * neckHW * 0.30, topY + 22 * unit, cx + s * neckHW * 0.56, topY + 14.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 0.88, topY + 23 * unit, cx + s * neckHW * 1.04, topY + 10.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 1.32, topY + 9 * unit, cx + s * neckHW * 1.02, topY - 1.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 0.50, topY - 3.5 * unit, cx + s * 0.8 * unit, topY + 4.5 * unit)
            ..close();
        } else {
          lobe
            ..cubicTo(cx + s * neckHW * 0.36, topY + 22 * unit, cx + s * shW * 0.94, topY + 19 * unit, cx + s * neckHW * 1.02, topY - 1.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 0.50, topY - 3.5 * unit, cx + s * 0.8 * unit, topY + 4.5 * unit)
            ..close();
        }
        canvas.drawPath(lobe, fill);
        canvas.drawPath(lobe, outline);
      }

    case CollarStyle.flatBoatBand:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final band = Path()
        ..moveTo(cx - neckHW * 1.30, topY - 1.5 * unit)
        ..quadraticBezierTo(cx, topY + 17.5 * unit, cx + neckHW * 1.30, topY - 1.5 * unit)
        ..lineTo(cx + neckHW * 0.98, topY - 2.8 * unit)
        ..quadraticBezierTo(cx, topY + 9.2 * unit, cx - neckHW * 0.98, topY - 2.8 * unit)
        ..close();
      canvas.drawPath(band, fill);
      canvas.drawPath(band, outline);
      // Crisp parallel double top-stitch edge echo
      canvas.drawPath(
        Path()
          ..moveTo(cx - neckHW * 1.18, topY - 0.5 * unit)
          ..quadraticBezierTo(cx, topY + 14.2 * unit, cx + neckHW * 1.18, topY - 0.5 * unit),
        FlatKitPalette.seamLine(
          width: 0.72 * unit,
          color: FlatKitPalette.seam.withValues(alpha: 0.58),
        ),
      );

    case CollarStyle.shawlRoll:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final roll = Path()
        ..moveTo(cx - neckHW * 1.24, topY - 4.0 * unit)
        ..cubicTo(cx - neckHW * 1.26, topY + 12 * unit, cx - neckHW * 0.62, topY + 28 * unit, cx, topY + 34 * unit)
        ..cubicTo(cx + neckHW * 0.62, topY + 28 * unit, cx + neckHW * 1.26, topY + 12 * unit, cx + neckHW * 1.24, topY - 4.0 * unit)
        ..lineTo(cx + neckHW * 0.90, topY - 6.0 * unit)
        ..quadraticBezierTo(cx + neckHW * 0.68, topY + 12 * unit, cx, topY + 22 * unit)
        ..quadraticBezierTo(cx - neckHW * 0.68, topY + 12 * unit, cx - neckHW * 0.90, topY - 6.0 * unit)
        ..close();
      canvas.drawPath(roll, fill);
      canvas.drawPath(roll, outline);
      // Soft inner roll crease
      canvas.drawPath(
        Path()
          ..moveTo(cx - neckHW * 1.06, topY - 1.5 * unit)
          ..quadraticBezierTo(cx, topY + 24 * unit, cx + neckHW * 1.06, topY - 1.5 * unit),
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.55)),
      );

    case CollarStyle.notchedLapel || CollarStyle.peakedLapel:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final isPeak = style == CollarStyle.peakedLapel;
      for (final s in const [-1.0, 1.0]) {
        final lapel = Path()..moveTo(cx, topY + 30 * unit);
        if (isPeak) {
          // Dramatic sharp upward peaked tuxedo wingtip
          lapel
            ..lineTo(cx + s * neckHW * 1.56, topY + 1.5 * unit)
            ..lineTo(cx + s * neckHW * 1.08, topY + 7.5 * unit)
            ..lineTo(cx + s * neckHW * 1.28, topY - 4.5 * unit)
            ..lineTo(cx + s * neckHW * 0.88, topY - 5.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 0.50, topY + 10 * unit, cx, topY + 30 * unit);
        } else {
          // Classic horizontal notch step between upper collar and lower lapel
          lapel
            ..lineTo(cx + s * neckHW * 1.38, topY + 11.5 * unit)
            ..lineTo(cx + s * neckHW * 0.96, topY + 8.5 * unit)
            ..lineTo(cx + s * neckHW * 1.26, topY + 3.0 * unit)
            ..lineTo(cx + s * neckHW * 0.94, topY - 4.5 * unit)
            ..quadraticBezierTo(cx + s * neckHW * 0.52, topY + 10 * unit, cx, topY + 30 * unit);
        }
        lapel.close();
        canvas.drawPath(lapel, fill);
        canvas.drawPath(lapel, outline);
      }

    case CollarStyle.queenAnneStand:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final stand = Path()
        ..moveTo(cx - neckHW * 1.06, topY + 1.5 * unit)
        ..cubicTo(cx - neckHW * 1.18, topY - 12 * unit, cx - neckHW * 0.80, topY - 17 * unit, cx, topY - 16 * unit)
        ..cubicTo(cx + neckHW * 0.80, topY - 17 * unit, cx + neckHW * 1.18, topY - 12 * unit, cx + neckHW * 1.06, topY + 1.5 * unit)
        ..quadraticBezierTo(cx, topY + 6.5 * unit, cx - neckHW * 1.06, topY + 1.5 * unit)
        ..close();
      canvas.drawPath(stand, fill);
      canvas.drawPath(stand, outline);
      canvas.drawLine(
        Offset(cx - neckHW * 0.94, topY - 5 * unit),
        Offset(cx + neckHW * 0.94, topY - 5 * unit),
        FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.50)),
      );

    case CollarStyle.halterTieBand:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final bw = neckHW * 2.02;
      final bh = 8.5 * unit;
      final band = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, topY - 3.5 * unit), width: bw, height: bh),
        Radius.circular(3.0 * unit),
      );
      canvas.drawRRect(band, fill);
      canvas.drawRRect(band, outline);
      // Hanging halter tie ribbons anchored cleanly inside the band ends
      for (final s in const [-1.0, 1.0]) {
        final anchorX = cx + s * bw * 0.43;
        canvas.drawPath(
          Path()
            ..moveTo(anchorX, topY + 0.5 * unit)
            ..quadraticBezierTo(anchorX + s * 2.5 * unit, topY + 11 * unit, anchorX + s * 5.0 * unit, topY + 20 * unit),
          outline,
        );
      }
      FlatKitPalette.drawButtonDot(canvas, Offset(cx, topY - 3.5 * unit), 1.45 * unit);

    case CollarStyle.pussyBowTieNeck:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      // Inner band behind bow
      final band = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, topY - 1.5 * unit), width: neckHW * 2.04, height: 6.5 * unit),
        Radius.circular(2.5 * unit),
      );
      canvas.drawRRect(band, fill);
      canvas.drawRRect(band, outline);
      // Wide sculpted bow loops + flowing angled tails
      for (final s in const [-1.0, 1.0]) {
        final tail = Path()
          ..moveTo(cx + s * 1.5 * unit, topY + 3.5 * unit)
          ..lineTo(cx + s * 9.5 * unit, topY + 27 * unit)
          ..lineTo(cx + s * 4.5 * unit, topY + 29 * unit)
          ..lineTo(cx, topY + 5.5 * unit)
          ..close();
        canvas.drawPath(tail, fill);
        canvas.drawPath(tail, outline);
        final loop = Path()
          ..moveTo(cx, topY + 2.5 * unit)
          ..cubicTo(cx + s * 18 * unit, topY - 10 * unit, cx + s * 22 * unit, topY + 14 * unit, cx, topY + 5.5 * unit)
          ..close();
        canvas.drawPath(loop, fill);
        canvas.drawPath(loop, outline);
      }
      final knot = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, topY + 3.2 * unit), width: 6.2 * unit, height: 6.8 * unit),
        Radius.circular(2.4 * unit),
      );
      canvas.drawRRect(knot, fill);
      canvas.drawRRect(knot, outline);

    case CollarStyle.jabotRuffleCollar:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final r = Path()..moveTo(cx - neckHW * 1.12, topY + 1.5 * unit);
      for (var i = 0; i < 6; i++) {
        final x0 = -1.12 + i * (2.24 / 6);
        final x1 = x0 + (2.24 / 6);
        final xm = (x0 + x1) * 0.5;
        r.quadraticBezierTo(cx + neckHW * xm, topY + 22 * unit, cx + neckHW * x1, topY + 7.5 * unit);
      }
      r
        ..lineTo(cx + neckHW * 1.00, topY - 4.5 * unit)
        ..lineTo(cx - neckHW * 1.00, topY - 4.5 * unit)
        ..close();
      canvas.drawPath(r, fill);
      canvas.drawPath(r, outline);
      // Soft vertical ruffle gather folds
      for (var i = 1; i < 6; i++) {
        final xF = -1.0 + i * (2.0 / 6);
        canvas.drawLine(
          Offset(cx + neckHW * xF * 0.90, topY - 3.0 * unit),
          Offset(cx + neckHW * xF * 1.06, topY + 8.5 * unit),
          FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.62)),
        );
      }

    case CollarStyle.capeletOverlay:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final cape = Path()
        ..moveTo(cx - neckHW * 1.04, topY - 2.5 * unit)
        ..lineTo(cx + neckHW * 1.04, topY - 2.5 * unit)
        ..quadraticBezierTo(cx + shW * 1.24, topY + 10 * unit, cx + shW * 1.12, topY + 27 * unit)
        ..quadraticBezierTo(cx, topY + 34 * unit, cx - shW * 1.12, topY + 27 * unit)
        ..quadraticBezierTo(cx - shW * 1.24, topY + 10 * unit, cx - neckHW * 1.04, topY - 2.5 * unit)
        ..close();
      canvas.drawPath(cape, fill);
      canvas.drawPath(cape, outline);
      // Radial cape drape folds
      for (final f in const [-0.58, -0.28, 0.28, 0.58]) {
        canvas.drawLine(
          Offset(cx + neckHW * f, topY - 1.5 * unit),
          Offset(cx + shW * f * 1.08, topY + 27 * unit),
          FlatKitPalette.seamLine(width: 0.72 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.50)),
        );
      }

    case CollarStyle.asymmetricWrapCollar:
      final unit = (neckHW / 24.0).clamp(0.70, 1.85);
      final wrap = Path()
        ..moveTo(cx - neckHW * 1.06, topY - 5.0 * unit)
        ..lineTo(cx + neckHW * 1.06, topY - 5.0 * unit)
        ..quadraticBezierTo(cx + neckHW * 0.92, topY + 10 * unit, cx + neckHW * 0.28, topY + 22 * unit)
        ..lineTo(cx - neckHW * 0.98, topY + 10 * unit)
        ..close();
      canvas.drawPath(wrap, fill);
      canvas.drawPath(wrap, outline);
      canvas.drawLine(
        Offset(cx - neckHW * 0.88, topY - 3.5 * unit),
        Offset(cx + neckHW * 0.24, topY + 18 * unit),
        FlatKitPalette.seamLine(width: 0.78 * unit, color: FlatKitPalette.seam.withValues(alpha: 0.55)),
      );
      FlatKitPalette.drawButtonDot(canvas, Offset(cx + neckHW * 0.26, topY + 14.5 * unit), 1.65 * unit);

    case CollarStyle.none:
      break;
  }
}
