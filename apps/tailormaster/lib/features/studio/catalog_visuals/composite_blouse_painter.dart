import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import '../step2_sketch_preview/fabric_swatches.dart';
import 'flat_kit_core.dart';
import 'flat_kit_details.dart';
import 'neck_visual_painter.dart';
import 'specs/b1_darted_family_spec.dart';
import 'specs/b2_belt_kerala_spec.dart';
import 'specs/b3_princess_spec.dart';
import 'specs/b4_katori_spec.dart';
import 'specs/b5_sabya_bracut_spec.dart';
import 'specs/b6_bustier_spec.dart';
import 'specs/b7_heritage_tie_spec.dart';
import 'specs/b8_peplum_jacket_halter_spec.dart';
import 'specs/b9_modern_strapless_spec.dart';
import 'specs/s1_set_in_sleeves_spec.dart';
import 'specs/s2_full_cap_sleeveless_spec.dart';
import 'specs/s3_strap_drape_spec.dart';
import 'specs/s4_puff_sleeves_spec.dart';
import 'specs/s5_vintage_sleeves_spec.dart';
import 'specs/s6_lantern_pliegues_spec.dart';
import 'specs/s7_cuffed_sleeves_spec.dart';
import 'specs/s8_bow_smocked_spec.dart';
import 'specs/s10_flutter_ruffle_spec.dart';
import 'specs/s11_petal_tulip_cape_spec.dart';
import 'specs/s12_cutout_slit_spec.dart';
import 'specs/s13_maggam_dolman_raglan_spec.dart';
import 'specs/s9_bell_sleeves_spec.dart';
import 'specs/three_dart_spec.dart';

enum CompositeViewMode { front, back }

/// Full assembled **TailorTrix-style vector flat** combining ALL `6` active
/// selections (`Body` × `Sleeve` × `Front/Back Neck` × `Collar` × `Back Drop`
/// × `Patch`) + selected fabric color / swatch / photo texture.
///
/// Shares the exact drawing primitives ([flat_kit_core.dart] &
/// [flat_kit_details.dart]) as every catalog picker card so there is **100%
/// single-source parity** between picker cards and `LIVE BLOUSE` (Wave 1).
class CompositeBlousePainter extends CustomPainter {
  const CompositeBlousePainter({
    required this.view,
    required this.family,
    required this.opening,
    required this.hasPatti,
    required this.sleeveStyle,
    required this.frontNeckStyle,
    required this.backNeckStyle,
    this.collarStyle = CollarStyle.none,
    this.backDropStyle = BackDropStyle.none,
    this.patchStyle = PatchStyle.none,
    this.baseColor,
    this.swatch,
    this.fabricImage,
    this.fabricTileScale = 1.0,
  });

  final CompositeViewMode view;
  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle sleeveStyle;
  final BasicNeckStyle frontNeckStyle;
  final BasicNeckStyle backNeckStyle;
  final CollarStyle collarStyle;
  final BackDropStyle backDropStyle;
  final PatchStyle patchStyle;
  final Color? baseColor;
  final FabricSwatchId? swatch;
  final ui.Image? fabricImage;
  final double fabricTileScale;

  bool get _isFront => view == CompositeViewMode.front;

  BasicNeckStyle get _effectiveNeck {
    if (!_isFront && backDropStyle != BackDropStyle.none) {
      // Window/keyhole/corset/lattice back drops physically require a high back
      // neck frame so the cutout sits on cloth instead of vanishing inside a deep U.
      const keepDeepNeck = {
        BackDropStyle.classicDoriLatkan,
        BackDropStyle.doubleDoriTie,
        BackDropStyle.scallopedBorderOpen,
        BackDropStyle.invisibleSideZipClosed,
      };
      if (!keepDeepNeck.contains(backDropStyle)) {
        return BasicNeckStyle.close;
      }
    }
    return _isFront ? frontNeckStyle : backNeckStyle;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final unit = math.min(w, h);
    final topY = h * 0.16;
    final hemY = family == BlouseFamily.peplum
        ? h * 0.63
        : family == BlouseFamily.longlineJacket
            ? h * 0.88
            : h * 0.83;
    final span = hemY - topY;
    final isHourglassDart = family == BlouseFamily.threeDart ||
        B1DartedFamilySpec.handles(family) ||
        B2BeltKeralaSpec.handles(family) ||
        B3PrincessSpec.handles(family) ||
        B4KatoriSpec.handles(family) ||
        B5SabyaBraCutSpec.handles(family) ||
        B6BustierSpec.handles(family) ||
        B7HeritageTieSpec.handles(family) ||
        B8PeplumJacketHalterSpec.handles(family) ||
        B9ModernStraplessSpec.handles(family);
    final isThreeDart = isHourglassDart;
    final strokeScale = (unit / 128.0).clamp(0.75, 2.2);
    final slvScale = 0.94 * S1SetInSleevesSpec.frameScaleMultiplier(sleeveStyle);
    final slvTopBias = S1SetInSleevesSpec.topBiasFor(sleeveStyle);
    final box = B8PeplumJacketHalterSpec.handles(family)
        ? B8PeplumJacketHalterSpec.computeBox(size, family, scaleFactor: slvScale)
        : isThreeDart
            ? ThreeDartSpec.computeBox(
                size,
                scaleFactor: slvScale,
                topBias: slvTopBias,
              )
        : FlatBodiceBox(
            cx: cx,
            topY: topY,
            armY: topY + span * 0.42,
            bustY: topY + span * 0.55,
            pattiY: hemY -
                span *
                    (family == BlouseFamily.madrasiBelt ||
                            family == BlouseFamily.sabyasachi ||
                            family == BlouseFamily.asymmetricPleatedSabyasachi
                        ? 0.27
                        : 0.19),
            hemY: hemY,
            shW: unit * 0.275,
            chestW: unit * 0.255,
            waistW: unit * 0.215,
          );

    final effectiveColor = family == BlouseFamily.keralaPlain
        ? B2BeltKeralaSpec.kasavuIvory
        : (baseColor ?? swatch?.baseColor ?? FlatKitPalette.paper);
    final activeCollar =
        CatalogCompatibility.isCollarCompatible(family, collarStyle)
            ? collarStyle
            : CollarStyle.none;
    final neckStyle = _effectiveNeck;
    final neckHW = neckHalfWidthFor(neckStyle, box.shW, collar: activeCollar);

    // 1. Subtle hollow neck back-edge hint arc (skip on TailorTrix-exact 3-Dart/B1 & strapless!)
    if (!isThreeDart &&
        family != BlouseFamily.tubeStrapless &&
        family != BlouseFamily.offShoulderBardot &&
        family != BlouseFamily.oneShoulderAsymmetric &&
        activeCollar == CollarStyle.none) {
      FlatKitPalette.drawHollowHintArc(
        canvas,
        box.cx,
        box.topY,
        neckHW,
        (_isFront ? 5.5 : 3.5) * strokeScale,
      );
    }

    // 2. Paired (or single-side) TailorTrix sleeves extending seamlessly from shoulders
    final effectiveSlv =
        CatalogCompatibility.effectiveSleeve(family, sleeveStyle);
    final singleSide = CatalogCompatibility.isSingleSleeveOnly(family) ||
        effectiveSlv == BasicSleeveStyle.oneShoulderDrape;
    if (family == BlouseFamily.offShoulderBardot) {
      B9ModernStraplessSpec.paintBardotBicepBands(
        canvas,
        box,
        strokeScale: strokeScale,
        fillColor: effectiveColor,
      );
    } else if (family != BlouseFamily.tubeStrapless) {
      for (final sideSign in (singleSide
          ? (_isFront ? const [-1.0] : const [1.0])
          : const [-1.0, 1.0])) {
        if (isThreeDart && S1SetInSleevesSpec.handles(effectiveSlv)) {
          S1SetInSleevesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
          if (family == BlouseFamily.keralaPlain &&
              (effectiveSlv == BasicSleeveStyle.short ||
                  effectiveSlv == BasicSleeveStyle.basic)) {
            B2BeltKeralaSpec.paintKasavuSleeveCuffBand(
              canvas,
              box,
              sign: sideSign,
              strokeScale: strokeScale,
              reachScale: effectiveSlv == BasicSleeveStyle.basic ? 1.0 : 0.88,
              isFront: _isFront,
            );
          }
        } else if (isThreeDart && S2FullCapSleevelessSpec.handles(effectiveSlv)) {
          S2FullCapSleevelessSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S3StrapDrapeSpec.handles(effectiveSlv)) {
          S3StrapDrapeSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S4PuffSleevesSpec.handles(effectiveSlv)) {
          S4PuffSleevesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S5VintageSleevesSpec.handles(effectiveSlv)) {
          S5VintageSleevesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S6LanternPlieguesSpec.handles(effectiveSlv)) {
          S6LanternPlieguesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S7CuffedSleevesSpec.handles(effectiveSlv)) {
          S7CuffedSleevesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S8BowSmockedSpec.handles(effectiveSlv)) {
          S8BowSmockedSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S9BellSleevesSpec.handles(effectiveSlv)) {
          S9BellSleevesSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S10FlutterRuffleSpec.handles(effectiveSlv)) {
          S10FlutterRuffleSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S11PetalTulipCapeSpec.handles(effectiveSlv)) {
          S11PetalTulipCapeSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S12CutoutSlitSpec.handles(effectiveSlv)) {
          S12CutoutSlitSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else if (isThreeDart && S13MaggamDolmanRaglanSpec.handles(effectiveSlv)) {
          S13MaggamDolmanRaglanSpec.paintAttached(
            canvas,
            box,
            sign: sideSign,
            style: effectiveSlv,
            strokeScale: strokeScale,
            fillColor: effectiveColor,
            isFront: _isFront,
          );
        } else {
          paintAttachedSleeveFlat(
            canvas,
            cx: box.cx,
            topY: box.topY,
            shY: box.shoulderSlopeY,
            armY: box.armY,
            shW: box.shW,
            chestW: box.chestW,
            unit: unit * 0.88,
            sign: sideSign,
            style: effectiveSlv,
            fillColor: effectiveColor,
          );
        }
      }
    }

    // 3. Main bodice silhouette shared 1-to-1 with picker cards
    final bodice = B9ModernStraplessSpec.handles(family)
        ? B9ModernStraplessSpec.buildBodicePath(
            box,
            family: family,
            isFront: _isFront,
          )
        : family == BlouseFamily.halterCholi
            ? B8PeplumJacketHalterSpec.buildHalterBodicePath(box, isFront: _isFront)
            : isThreeDart
                ? ThreeDartSpec.buildBodicePath(
                    box,
                    neckStyle: neckStyle,
                    isFront: _isFront,
                    collarStyle: activeCollar,
                    basqueDipRatio: B6BustierSpec.basqueDipFor(family),
                  )
        : buildBodiceFlatPath(
            box,
            family: family,
            neckStyle: neckStyle,
            isFront: _isFront,
            collarStyle: activeCollar,
          );
    final bounds = bodice.getBounds();

    canvas.drawPath(bodice, FlatKitPalette.fill(effectiveColor));

    // Optional live gallery photo texture or procedural fabric swatch pattern
    if (fabricImage != null && family != BlouseFamily.keralaPlain) {
      canvas.save();
      canvas.clipPath(bodice);
      final img = fabricImage!;
      final s = ((bounds.width / math.max(1, img.width)) * 0.55 * fabricTileScale)
          .clamp(0.05, 4.0);
      final mat = Matrix4.identity()..scaleByDouble(s, s, 1.0, 1.0);
      canvas.drawRect(
        bounds,
        Paint()
          ..shader = ImageShader(
            img,
            TileMode.repeated,
            TileMode.repeated,
            mat.storage,
          ),
      );
      canvas.restore();
    } else if (swatch != null && family != BlouseFamily.keralaPlain) {
      canvas.save();
      canvas.clipPath(bodice);
      paintFabricSwatch(
        canvas,
        bounds,
        swatch!,
        scale: fabricTileScale * 0.72,
      );
      canvas.restore();
    }

    // 4. Internal construction seams, darts, cups, belts & active patch overlay
    canvas.save();
    canvas.clipPath(bodice);
    if (B9ModernStraplessSpec.handles(family)) {
      B9ModernStraplessSpec.paintConstruction(
        canvas,
        box,
        family: family,
        isFront: _isFront,
        strokeScale: strokeScale,
      );
    } else if (B8PeplumJacketHalterSpec.handles(family)) {
      B8PeplumJacketHalterSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
      );
    } else if (B7HeritageTieSpec.handles(family)) {
      B7HeritageTieSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B6BustierSpec.handles(family)) {
      B6BustierSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B5SabyaBraCutSpec.handles(family)) {
      B5SabyaBraCutSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B4KatoriSpec.handles(family)) {
      B4KatoriSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B3PrincessSpec.handles(family)) {
      B3PrincessSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B2BeltKeralaSpec.handles(family)) {
      B2BeltKeralaSpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (B1DartedFamilySpec.handles(family)) {
      B1DartedFamilySpec.paintConstruction(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else if (isThreeDart) {
      ThreeDartSpec.paintConstruction(
        canvas,
        box,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
        strokeScale: strokeScale,
        neckStyle: neckStyle,
        collarStyle: activeCollar,
      );
    } else {
      paintBodyConstructionFlat(
        canvas,
        box,
        family: family,
        opening: opening,
        hasPatti: hasPatti,
        isFront: _isFront,
      );
    }

    if (patchStyle != PatchStyle.none) {
      paintPatchFlat(
        canvas,
        box,
        neckStyle,
        patchStyle,
        collar: activeCollar,
        isFront: _isFront,
        neckHWOverride: isThreeDart
            ? ThreeDartSpec.neckHalfWidth(
                neckStyle,
                box.shW,
                collar: activeCollar,
                isFront: _isFront,
                h: box.height,
              )
            : null,
        neckBotYOverride: isThreeDart
            ? ThreeDartSpec.neckBottomY(neckStyle, box.topY, box.hemY, isFront: _isFront, collar: activeCollar)
            : null,
        neckTracer: isThreeDart
            ? (p, cX, tY, hw, bY, st) => ThreeDartSpec.traceNeck(p, cX, tY, hw, bY, st, isFront: _isFront)
            : null,
      );
    }

    // Subtle placket buttons on open side when no back drop overrides spine
    final showPlacket = !isThreeDart &&
        ((_isFront && opening == BlouseOpening.frontOpen) ||
            (!_isFront &&
                opening == BlouseOpening.backOpen &&
                backDropStyle == BackDropStyle.none));
    if (showPlacket &&
        family != BlouseFamily.angrakhaWrap &&
        family != BlouseFamily.oneShoulderAsymmetric &&
        family != BlouseFamily.tubeStrapless) {
      final nBot = neckBottomYFor(
        neckStyle,
        topY,
        hemY,
        isFront: _isFront,
        collar: activeCollar,
      );
      canvas.drawLine(
        Offset(cx, nBot),
        Offset(cx, hemY),
        FlatKitPalette.seamLine(width: 1.05, color: FlatKitPalette.ink),
      );
      for (var i = 1; i <= 3; i++) {
        final py = nBot + (hemY - nBot) * (i / 4);
        FlatKitPalette.drawButtonDot(canvas, Offset(cx, py), 1.9);
      }
    }

    // Back Drop inside bodice clip
    if (!_isFront && backDropStyle != BackDropStyle.none) {
      paintBackDropFlat(canvas, box, backDropStyle);
    }
    canvas.restore();

    // 5. Crisp TailorTrix blueprint-navy outer contour
    canvas.drawPath(
      bodice,
      FlatKitPalette.outline(
        width: (isThreeDart ? 1.85 * strokeScale : 1.65),
        color: isThreeDart ? ThreeDartSpec.inkOuter : FlatKitPalette.ink,
      ),
    );

    if (isThreeDart && effectiveSlv == BasicSleeveStyle.kimonoRaglan) {
      S13MaggamDolmanRaglanSpec.paintRaglanSeamOverlay(
        canvas,
        box,
        neckHW: ThreeDartSpec.neckHalfWidth(
          neckStyle,
          box.shW,
          collar: activeCollar,
          isFront: _isFront,
          h: box.height,
        ),
        strokeScale: strokeScale,
        isFront: _isFront,
      );
    }

    // Re-draw exterior back-drop ties/bows/latkans unclipped so tassels drape freely
    if (!_isFront && family == BlouseFamily.tieBackCholi) {
      B7HeritageTieSpec.paintTieBackRibbons(canvas, box, strokeScale: strokeScale);
    }
    if (!_isFront &&
        (backDropStyle == BackDropStyle.classicDoriLatkan ||
            backDropStyle == BackDropStyle.doubleDoriTie ||
            backDropStyle == BackDropStyle.singleBowNape ||
            backDropStyle == BackDropStyle.oversizedStatementBow ||
            backDropStyle == BackDropStyle.twinPetalDrop)) {
      paintBackDropFlat(canvas, box, backDropStyle);
    }

    // 6. Peplum flared circular skirt / Halter back straps (unclipped!)
    if (!_isFront && family == BlouseFamily.halterCholi) {
      B8PeplumJacketHalterSpec.paintHalterBackStraps(
        canvas,
        box,
        strokeScale: strokeScale,
      );
    }
    if (family == BlouseFamily.peplum) {
      B8PeplumJacketHalterSpec.paintPeplumSkirt(
        canvas,
        box,
        strokeScale: strokeScale,
        fillColor: effectiveColor,
      );
    }

    // 7. Active Neckline Accent (choker band, bow, keyhole, cowl folds, crescent)
    if (activeCollar == CollarStyle.none &&
        family != BlouseFamily.tubeStrapless &&
        family != BlouseFamily.offShoulderBardot &&
        family != BlouseFamily.oneShoulderAsymmetric) {
      final neckTopY = box.topY + (isThreeDart ? box.height * 0.004 : 0.0);
      final neckBotY = isThreeDart
          ? ThreeDartSpec.neckBottomY(
              neckStyle,
              box.topY,
              box.hemY,
              isFront: _isFront,
              collar: activeCollar,
            )
          : neckBottomYFor(
              neckStyle,
              box.topY,
              box.hemY,
              isFront: _isFront,
              collar: activeCollar,
            );
      paintNeckAccentOverlay(
        canvas,
        cx: box.cx,
        topY: neckTopY,
        neckHW: neckHW,
        neckBotY: neckBotY,
        style: neckStyle,
        strokeScale: strokeScale,
        fillColor: baseColor != null ? effectiveColor : null,
      );
    }

    // 8. Active Collar seated squarely on neckline seam
    if (activeCollar != CollarStyle.none) {
      paintCollarFlat(
        canvas,
        cx: box.cx,
        topY: box.topY,
        shW: box.shW,
        neckHW: neckHW,
        style: activeCollar,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CompositeBlousePainter old) =>
      old.view != view ||
      old.family != family ||
      old.opening != opening ||
      old.hasPatti != hasPatti ||
      old.sleeveStyle != sleeveStyle ||
      old.frontNeckStyle != frontNeckStyle ||
      old.backNeckStyle != backNeckStyle ||
      old.collarStyle != collarStyle ||
      old.backDropStyle != backDropStyle ||
      old.patchStyle != patchStyle ||
      old.baseColor != baseColor ||
      old.swatch != swatch ||
      old.fabricImage != fabricImage ||
      old.fabricTileScale != fabricTileScale;
}
