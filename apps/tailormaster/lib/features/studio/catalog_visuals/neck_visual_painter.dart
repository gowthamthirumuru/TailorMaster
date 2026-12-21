import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';
import 'specs/three_dart_spec.dart';

/// Shared neck-accent renderer used identically by BOTH [NeckVisualPainter]
/// (picker cards) and [CompositeBlousePainter] (`LIVE BLOUSE`) so signature
/// trims/bands/cutouts (`chokerHighBand`, `crescentSplit`, `ribbonPinch`,
/// `keyhole`/`keyholeRound`, `cowlDraped`) never drift between card and preview.
void paintNeckAccentOverlay(
  Canvas canvas, {
  required double cx,
  required double topY,
  required double neckHW,
  required double neckBotY,
  required BasicNeckStyle style,
  required double strokeScale,
  Color? fillColor,
  bool isCard = false,
}) {
  final d = math.max(1.0, neckBotY - topY);
  if (style == BasicNeckStyle.chokerHighBand) {
    final bandH = isCard ? math.max(10.0, d * 0.78) : math.max(7.0, d * 0.56);
    final bandW = neckHW * 2.02;
    final rect = Rect.fromCenter(
      center: Offset(cx, topY - bandH * 0.14),
      width: bandW,
      height: bandH,
    );
    final band = RRect.fromRectAndRadius(rect, Radius.circular(bandH * 0.24));
    final bandFill = fillColor ?? FlatKitPalette.featureBlue;
    canvas.drawRRect(band, FlatKitPalette.fill(bandFill));
    canvas.drawRRect(
      band,
      FlatKitPalette.outline(
        width: (isCard ? 1.55 : 1.35) * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );
    // Subtle center top-stitch line across the choker stand band
    canvas.drawLine(
      Offset(rect.left + 2.5, rect.center.dy),
      Offset(rect.right - 2.5, rect.center.dy),
      FlatKitPalette.seamLine(
        width: 0.72 * strokeScale,
        color: ThreeDartSpec.inkFine.withValues(alpha: 0.58),
      ),
    );
  } else if (style == BasicNeckStyle.crescentSplit) {
    final cw = math.max(14.0, neckHW * 0.78);
    final ch = math.max(5.5, d * 0.18);
    final cres = Path()
      ..addOval(
        Rect.fromCenter(center: Offset(cx, neckBotY + ch * 1.15), width: cw, height: ch),
      );
    canvas.drawPath(cres, FlatKitPalette.fill(FlatKitPalette.paper));
    canvas.drawPath(
      cres,
      FlatKitPalette.outline(
        width: 1.25 * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );
  } else if (style == BasicNeckStyle.ribbonPinch) {
    final bowY = topY + d * 0.56;
    final rx = math.max(7.5, neckHW * 0.34);
    final ry = math.max(4.5, d * 0.13);
    for (final s in const [-1.0, 1.0]) {
      final oval = Rect.fromCenter(
        center: Offset(cx + s * rx * 0.56, bowY),
        width: rx,
        height: ry,
      );
      canvas.drawOval(oval, FlatKitPalette.fill(FlatKitPalette.featureRose));
      canvas.drawOval(
        oval,
        FlatKitPalette.outline(width: 1.0 * strokeScale, color: ThreeDartSpec.inkOuter),
      );
    }
    FlatKitPalette.drawButtonDot(canvas, Offset(cx, bowY), 2.0 * strokeScale);
  } else if (style == BasicNeckStyle.keyhole || style == BasicNeckStyle.keyholeRound) {
    final by = topY + d * (style == BasicNeckStyle.keyholeRound ? 0.21 : 0.19);
    FlatKitPalette.drawButtonDot(
      canvas,
      Offset(cx, by),
      2.2 * strokeScale,
    );
  } else if (style == BasicNeckStyle.cowlDraped) {
    final seam = FlatKitPalette.seamLine(
      width: 0.90 * strokeScale,
      color: ThreeDartSpec.inkFine,
    );
    for (var i = 1; i <= 3; i++) {
      final dy = topY + d * (0.40 + i * 0.17);
      final drop = i * (isCard ? 3.2 : 2.2) * strokeScale;
      canvas.drawPath(
        Path()
          ..moveTo(cx - neckHW * 0.86, topY + drop)
          ..quadraticBezierTo(cx, dy, cx + neckHW * 0.86, topY + drop),
        seam,
      );
    }
  }
}

/// Crisp **TailorTrix-style floating minimalist neckline card** matching the
/// exact competitor Necks reference (`Glass`, `Matka`, `Round`, `Pan`):
/// pure `#FFFFFF` surface, floating blueprint-navy shoulder stubs, and exact
/// single-source neckline contour via [ThreeDartSpec.traceNeck].
class NeckVisualPainter extends CustomPainter {
  const NeckVisualPainter({
    required this.style,
    this.isFront = true,
    this.baseColor,
  });

  final BasicNeckStyle style;
  final bool isFront;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final strokeScale = (math.min(w, h) / 110.0).clamp(0.75, 1.55);

    // Floating TailorTrix neckline viewport framing (generous shoulder stubs!)
    final shW = w * 0.37;
    final topY = style == BasicNeckStyle.chokerHighBand ? h * 0.34 : h * 0.23;
    final hemY = h * 1.04;
    final shDrop = math.max(1.5, h * 0.020);
    final neckHW = ThreeDartSpec.neckHalfWidth(style, shW, isFront: isFront);
    final neckBotY = ThreeDartSpec.neckBottomY(
      style,
      topY,
      hemY,
      isFront: isFront,
    );

    // 1. Subtle whisper-light tint inside neck opening so silhouette reads instantly
    final hollow = Path()..moveTo(cx - neckHW, topY);
    ThreeDartSpec.traceNeck(
      hollow,
      cx,
      topY,
      neckHW,
      neckBotY,
      style,
      isFront: isFront,
    );
    hollow.close();
    canvas.drawPath(
      hollow,
      FlatKitPalette.fill(FlatKitPalette.faintShadow.withValues(alpha: 0.42)),
    );

    // Subtle collarbone back-depth hint arc for open front necks
    if (style != BasicNeckStyle.chokerHighBand) {
      FlatKitPalette.drawHollowHintArc(
        canvas,
        cx,
        topY,
        neckHW,
        isFront ? math.max(3.0, h * 0.038) : math.max(2.0, h * 0.022),
      );
    }

    // 2. Crisp continuous TailorTrix shoulder-line → neckline → shoulder-line ink
    final line = Path()
      ..moveTo(cx - shW, topY + shDrop)
      ..lineTo(cx - neckHW, topY);
    ThreeDartSpec.traceNeck(
      line,
      cx,
      topY,
      neckHW,
      neckBotY,
      style,
      isFront: isFront,
    );
    line.lineTo(cx + shW, topY + shDrop);

    canvas.drawPath(
      line,
      FlatKitPalette.outline(
        width: 2.05 * strokeScale,
        color: ThreeDartSpec.inkOuter,
      ),
    );

    // 3. Signature neckline accent (choker band, bow, keyhole, cowl folds, crescent)
    paintNeckAccentOverlay(
      canvas,
      cx: cx,
      topY: topY,
      neckHW: neckHW,
      neckBotY: neckBotY,
      style: style,
      strokeScale: strokeScale,
      fillColor: baseColor,
      isCard: true,
    );

    // Subtle ★ signature dot bottom-right
    if (style.label.startsWith('★')) {
      final dotR = math.min(3.5, w * 0.03);
      canvas.drawCircle(
        Offset(w * 0.90, h * 0.87),
        dotR,
        FlatKitPalette.fill(FlatKitPalette.featureGold),
      );
      canvas.drawCircle(
        Offset(w * 0.90, h * 0.87),
        dotR,
        FlatKitPalette.outline(width: 0.9, color: FlatKitPalette.goldStroke),
      );
    }
  }

  @override
  bool shouldRepaint(covariant NeckVisualPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.isFront != isFront ||
      oldDelegate.baseColor != baseColor;
}
