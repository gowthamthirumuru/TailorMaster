import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/features/studio/catalog_visuals/backdrop_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/body_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/collar_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/neck_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/patch_visual_painter.dart';
import 'package:tailormaster/features/studio/catalog_visuals/sleeve_visual_painter.dart';

Future<Uint8List> _renderBytes(CustomPainter painter) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  painter.paint(canvas, const Size(116, 102));
  final pic = rec.endRecording();
  final img = await pic.toImage(116, 102);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  return bytes!.buffer.asUint8List();
}

int _diffPixels(Uint8List a, Uint8List b) {
  var diff = 0;
  for (var i = 0; i < a.length; i += 4) {
    if ((a[i] - b[i]).abs() > 6 ||
        (a[i + 1] - b[i + 1]).abs() > 6 ||
        (a[i + 2] - b[i + 2]).abs() > 6) {
      diff++;
    }
  }
  return diff;
}

void main() {
  test('all 195+ catalog visual painters render cleanly with zero exceptions', () async {
    for (final f in BlouseFamily.values) {
      expect((await _renderBytes(BodyVisualPainter(family: f))).isNotEmpty, isTrue);
    }
    for (final s in BasicSleeveStyle.values) {
      expect((await _renderBytes(SleeveVisualPainter(style: s))).isNotEmpty, isTrue);
    }
    for (final n in BasicNeckStyle.values) {
      expect((await _renderBytes(NeckVisualPainter(style: n, isFront: true))).isNotEmpty, isTrue);
      expect((await _renderBytes(NeckVisualPainter(style: n, isFront: false))).isNotEmpty, isTrue);
    }
    for (final c in CollarStyle.values) {
      expect((await _renderBytes(CollarVisualPainter(style: c))).isNotEmpty, isTrue);
    }
    for (final b in BackDropStyle.values) {
      expect((await _renderBytes(BackDropVisualPainter(style: b))).isNotEmpty, isTrue);
    }
    for (final p in PatchStyle.values) {
      expect((await _renderBytes(PatchVisualPainter(style: p))).isNotEmpty, isTrue);
    }
  });

  test('key silhouettes within every category are visually distinct at pixel level', () async {
    // Bodies
    final b3 = await _renderBytes(const BodyVisualPainter(family: BlouseFamily.threeDart));
    final bDk = await _renderBytes(const BodyVisualPainter(family: BlouseFamily.doubleKatori));
    final bCor = await _renderBytes(const BodyVisualPainter(family: BlouseFamily.corsetBustier));
    final bPep = await _renderBytes(const BodyVisualPainter(family: BlouseFamily.peplum));
    final bAng = await _renderBytes(const BodyVisualPainter(family: BlouseFamily.angrakhaWrap));
    expect(_diffPixels(b3, bDk), greaterThan(80));
    expect(_diffPixels(b3, bCor), greaterThan(200));
    expect(_diffPixels(b3, bPep), greaterThan(500));
    expect(_diffPixels(b3, bAng), greaterThan(100));

    // Sleeves
    final sPuff = await _renderBytes(const SleeveVisualPainter(style: BasicSleeveStyle.puff));
    final sDPuff = await _renderBytes(const SleeveVisualPainter(style: BasicSleeveStyle.doublePuff));
    final sVic = await _renderBytes(const SleeveVisualPainter(style: BasicSleeveStyle.victorian));
    final sPli = await _renderBytes(const SleeveVisualPainter(style: BasicSleeveStyle.plieguesAccordion));
    final sCold = await _renderBytes(const SleeveVisualPainter(style: BasicSleeveStyle.coldShoulder));
    expect(_diffPixels(sPuff, sDPuff), greaterThan(200));
    expect(_diffPixels(sPuff, sVic), greaterThan(200));
    expect(_diffPixels(sVic, sPli), greaterThan(200));
    expect(_diffPixels(sPuff, sCold), greaterThan(200));

    // Necks (Pot 1..6 + key shapes)
    final nP1 = await _renderBytes(const NeckVisualPainter(style: BasicNeckStyle.potTearPoint, isFront: false));
    final nP2 = await _renderBytes(const NeckVisualPainter(style: BasicNeckStyle.potDiamondDrop, isFront: false));
    final nP4 = await _renderBytes(const NeckVisualPainter(style: BasicNeckStyle.potBellTriangle, isFront: false));
    final nP5 = await _renderBytes(const NeckVisualPainter(style: BasicNeckStyle.potDomeSquare, isFront: false));
    final nP6 = await _renderBytes(const NeckVisualPainter(style: BasicNeckStyle.potScallopedBase, isFront: false));
    expect(_diffPixels(nP1, nP2), greaterThan(80));
    expect(_diffPixels(nP2, nP4), greaterThan(80));
    expect(_diffPixels(nP4, nP5), greaterThan(80));
    expect(_diffPixels(nP5, nP6), greaterThan(80));

    // Collars
    final cMan = await _renderBytes(const CollarVisualPainter(style: CollarStyle.mandarinStand));
    final cPan = await _renderBytes(const CollarVisualPainter(style: CollarStyle.peterPanRounded));
    final cBow = await _renderBytes(const CollarVisualPainter(style: CollarStyle.pussyBowTieNeck));
    expect(_diffPixels(cMan, cPan), greaterThan(150));
    expect(_diffPixels(cPan, cBow), greaterThan(150));

    // Back Drops
    final dKey = await _renderBytes(const BackDropVisualPainter(style: BackDropStyle.keyholeDrop));
    final dDia = await _renderBytes(const BackDropVisualPainter(style: BackDropStyle.diamondWindow));
    final dBut = await _renderBytes(const BackDropVisualPainter(style: BackDropStyle.butterflyTwinWings));
    final dCor = await _renderBytes(const BackDropVisualPainter(style: BackDropStyle.corsetLaceUp));
    expect(_diffPixels(dKey, dDia), greaterThan(100));
    expect(_diffPixels(dDia, dBut), greaterThan(100));
    expect(_diffPixels(dBut, dCor), greaterThan(150));

    // Patches
    final p1 = await _renderBytes(const PatchVisualPainter(style: PatchStyle.model1VMedallion));
    final p2 = await _renderBytes(const PatchVisualPainter(style: PatchStyle.model2CradleArch));
    final pTmp = await _renderBytes(const PatchVisualPainter(style: PatchStyle.templeGopuramPatch));
    expect(_diffPixels(p1, p2), greaterThan(120));
    expect(_diffPixels(p1, pTmp), greaterThan(120));
  });
}
