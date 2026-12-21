import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_core.dart';
import 'flat_kit_details.dart';
import 'specs/b1_darted_family_spec.dart';
import 'specs/b2_belt_kerala_spec.dart';
import 'specs/b3_princess_spec.dart';
import 'specs/b4_katori_spec.dart';
import 'specs/b5_sabya_bracut_spec.dart';
import 'specs/b6_bustier_spec.dart';
import 'specs/b7_heritage_tie_spec.dart';
import 'specs/b8_peplum_jacket_halter_spec.dart';
import 'specs/b9_modern_strapless_spec.dart';
import 'specs/three_dart_spec.dart';

/// Crisp **TailorTrix-style white-background vector line-art flat** for ALL
/// `27` [BlouseFamily] catalog cards — ZERO flat peach skin blocks, single
/// source of truth shared with [CompositeBlousePainter].
class BodyVisualPainter extends CustomPainter {
  const BodyVisualPainter({
    required this.family,
    this.opening = BlouseOpening.backOpen,
    this.hasPatti = true,
    this.baseColor,
  });

  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    FlatKitPalette.paintCardBackground(canvas, size);
    final w = size.width;
    final h = size.height;
    final unit = math.min(w, h);
    final strokeScale = (unit / 110.0).clamp(0.75, 2.2);

    // Batch B0–B9 hand-crafted TailorTrix-exact specs (ALL 27 / 27 Blouse Bodies!)
    if (family == BlouseFamily.threeDart ||
        B1DartedFamilySpec.handles(family) ||
        B2BeltKeralaSpec.handles(family) ||
        B3PrincessSpec.handles(family) ||
        B4KatoriSpec.handles(family) ||
        B5SabyaBraCutSpec.handles(family) ||
        B6BustierSpec.handles(family) ||
        B7HeritageTieSpec.handles(family) ||
        B8PeplumJacketHalterSpec.handles(family) ||
        B9ModernStraplessSpec.handles(family)) {
      final box = B8PeplumJacketHalterSpec.handles(family)
          ? B8PeplumJacketHalterSpec.computeBox(size, family, scaleFactor: 0.94)
          : ThreeDartSpec.computeBox(size, scaleFactor: 0.94);
      final bodyFill = family == BlouseFamily.keralaPlain
          ? B2BeltKeralaSpec.kasavuIvory
          : FlatKitPalette.paper;
      if (family == BlouseFamily.offShoulderBardot) {
        B9ModernStraplessSpec.paintBardotBicepBands(
          canvas,
          box,
          strokeScale: strokeScale,
          fillColor: bodyFill,
        );
      } else if (family == BlouseFamily.oneShoulderAsymmetric) {
        ThreeDartSpec.paintCardShortSleeve(
          canvas,
          box,
          sign: -1.0,
          strokeScale: strokeScale,
          fillColor: bodyFill,
        );
      } else if (family != BlouseFamily.halterCholi &&
          family != BlouseFamily.tubeStrapless) {
        for (final s in const [-1.0, 1.0]) {
          ThreeDartSpec.paintCardShortSleeve(
            canvas,
            box,
            sign: s,
            strokeScale: strokeScale,
            fillColor: bodyFill,
          );
          if (family == BlouseFamily.keralaPlain) {
            B2BeltKeralaSpec.paintKasavuSleeveCuffBand(
              canvas,
              box,
              sign: s,
              strokeScale: strokeScale,
            );
          }
        }
      }
      final bodice = B9ModernStraplessSpec.handles(family)
          ? B9ModernStraplessSpec.buildBodicePath(box, family: family, isFront: true)
          : family == BlouseFamily.halterCholi
              ? B8PeplumJacketHalterSpec.buildHalterBodicePath(box, isFront: true)
              : ThreeDartSpec.buildBodicePath(
                  box,
                  neckStyle: BasicNeckStyle.round,
                  isFront: true,
                  basqueDipRatio: B6BustierSpec.basqueDipFor(family),
                );
      canvas.drawPath(bodice, FlatKitPalette.fill(bodyFill));
      canvas.save();
      canvas.clipPath(bodice);
      if (B9ModernStraplessSpec.handles(family)) {
        B9ModernStraplessSpec.paintConstruction(
          canvas,
          box,
          family: family,
          isFront: true,
          strokeScale: strokeScale,
        );
      } else if (B8PeplumJacketHalterSpec.handles(family)) {
        B8PeplumJacketHalterSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B7HeritageTieSpec.handles(family)) {
        B7HeritageTieSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B6BustierSpec.handles(family)) {
        B6BustierSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B5SabyaBraCutSpec.handles(family)) {
        B5SabyaBraCutSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B4KatoriSpec.handles(family)) {
        B4KatoriSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B3PrincessSpec.handles(family)) {
        B3PrincessSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B2BeltKeralaSpec.handles(family)) {
        B2BeltKeralaSpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else if (B1DartedFamilySpec.handles(family)) {
        B1DartedFamilySpec.paintConstruction(
          canvas,
          box,
          family: family,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      } else {
        ThreeDartSpec.paintConstruction(
          canvas,
          box,
          opening: opening,
          hasPatti: hasPatti,
          isFront: true,
          strokeScale: strokeScale,
          neckStyle: BasicNeckStyle.round,
        );
      }
      canvas.restore();
      canvas.drawPath(
        bodice,
        FlatKitPalette.outline(
          width: 1.85 * strokeScale,
          color: ThreeDartSpec.inkOuter,
        ),
      );
      if (family == BlouseFamily.peplum) {
        B8PeplumJacketHalterSpec.paintPeplumSkirt(
          canvas,
          box,
          strokeScale: strokeScale,
          fillColor: bodyFill,
        );
      }
      return;
    }
    final cx = w * 0.5;
    final topY = h * 0.14;
    final hemY = family == BlouseFamily.peplum
        ? h * 0.62
        : family == BlouseFamily.longlineJacket
            ? h * 0.88
            : h * 0.84;
    final span = hemY - topY;
    final box = FlatBodiceBox(
      cx: cx,
      topY: topY,
      armY: topY + span * 0.42,
      bustY: topY + span * 0.56,
      pattiY: hemY -
          span *
              (family == BlouseFamily.madrasiBelt ||
                      family == BlouseFamily.sabyasachi ||
                      family == BlouseFamily.asymmetricPleatedSabyasachi
                  ? 0.28
                  : 0.19),
      hemY: hemY,
      shW: unit * 0.27,
      chestW: unit * 0.255,
      waistW: unit * 0.215,
    );

    // 1. Symmetrical crisp TailorTrix short sleeves (skip on strapless/halter/bardot)
    final skipSleeves = family == BlouseFamily.tubeStrapless ||
        family == BlouseFamily.offShoulderBardot ||
        family == BlouseFamily.halterCholi;
    final singleLeft = family == BlouseFamily.oneShoulderAsymmetric;
    if (!skipSleeves) {
      for (final s in (singleLeft ? const [-1.0] : const [-1.0, 1.0])) {
        paintAttachedSleeveFlat(
          canvas,
          cx: box.cx,
          topY: box.topY,
          shY: box.shoulderSlopeY,
          armY: box.armY,
          shW: box.shW,
          chestW: box.chestW,
          unit: unit * 0.78,
          sign: s,
          style: BasicSleeveStyle.short,
          fillColor: FlatKitPalette.paper,
        );
      }
    }

    // 2. Subtle neck hollow hint arc behind top shoulder line
    if (!skipSleeves && family != BlouseFamily.oneShoulderAsymmetric) {
      FlatKitPalette.drawHollowHintArc(
        canvas,
        cx,
        topY,
        neckHalfWidthFor(BasicNeckStyle.round, box.shW),
        5.5,
      );
    }

    // 3. Bodice silhouette + clipped construction seams (exact parity w/ Live Blouse!)
    final bodice = buildBodiceFlatPath(
      box,
      family: family,
      neckStyle: BasicNeckStyle.round,
      isFront: true,
    );
    canvas.drawPath(bodice, FlatKitPalette.fill(FlatKitPalette.paper));
    canvas.save();
    canvas.clipPath(bodice);
    paintBodyConstructionFlat(
      canvas,
      box,
      family: family,
      opening: opening,
      hasPatti: hasPatti,
      isFront: true,
    );
    canvas.restore();
    canvas.drawPath(bodice, FlatKitPalette.outline(width: 1.55));

    // 4. Flared pleated peplum skirt
    if (family == BlouseFamily.peplum) {
      paintPeplumSkirtFlat(canvas, box, h * 0.91);
    }

    // 5. Subtle ★ signature dot bottom-right (never collides w/ top-right checkmark)
    if (family.label.startsWith('★')) {
      canvas.drawCircle(
        Offset(w * 0.90, h * 0.87),
        3.5,
        FlatKitPalette.fill(FlatKitPalette.featureGold),
      );
      canvas.drawCircle(
        Offset(w * 0.90, h * 0.87),
        3.5,
        FlatKitPalette.outline(width: 0.9, color: FlatKitPalette.goldStroke),
      );
    }
  }

  @override
  bool shouldRepaint(covariant BodyVisualPainter oldDelegate) =>
      oldDelegate.family != family ||
      oldDelegate.opening != opening ||
      oldDelegate.hasPatti != hasPatti ||
      oldDelegate.baseColor != baseColor;
}
