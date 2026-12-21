import 'package:flutter/material.dart';
import 'package:pattern_core/pattern_core.dart';

import 'flat_kit_details.dart';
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

/// Crisp **TailorTrix-style white-background symmetrical paired sleeve flat**
/// rendering ALL `42` [BasicSleeveStyle] variations — zero peach skin stumps!
class SleeveVisualPainter extends CustomPainter {
  const SleeveVisualPainter({required this.style, this.baseColor});

  final BasicSleeveStyle style;
  final Color? baseColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (S1SetInSleevesSpec.handles(style)) {
      S1SetInSleevesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S2FullCapSleevelessSpec.handles(style)) {
      S2FullCapSleevelessSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S3StrapDrapeSpec.handles(style)) {
      S3StrapDrapeSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S4PuffSleevesSpec.handles(style)) {
      S4PuffSleevesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S5VintageSleevesSpec.handles(style)) {
      S5VintageSleevesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S6LanternPlieguesSpec.handles(style)) {
      S6LanternPlieguesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S7CuffedSleevesSpec.handles(style)) {
      S7CuffedSleevesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S8BowSmockedSpec.handles(style)) {
      S8BowSmockedSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S9BellSleevesSpec.handles(style)) {
      S9BellSleevesSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S10FlutterRuffleSpec.handles(style)) {
      S10FlutterRuffleSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S11PetalTulipCapeSpec.handles(style)) {
      S11PetalTulipCapeSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S12CutoutSlitSpec.handles(style)) {
      S12CutoutSlitSpec.paintPairCard(canvas, size, style);
      return;
    }
    if (S13MaggamDolmanRaglanSpec.handles(style)) {
      S13MaggamDolmanRaglanSpec.paintPairCard(canvas, size, style);
      return;
    }
    paintSleevePairFlat(canvas, size, style);
  }

  @override
  bool shouldRepaint(covariant SleeveVisualPainter oldDelegate) =>
      oldDelegate.style != style || oldDelegate.baseColor != baseColor;
}
