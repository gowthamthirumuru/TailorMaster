import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:tailormaster/core/theme/studio_themes.dart';
import 'package:tailormaster/features/studio/catalog_visuals/composite_blouse_painter.dart';
import 'package:tailormaster/features/studio/step1_style_builder/style_builder_screen.dart';

Future<Uint8List> _renderComposite(CompositeBlousePainter painter) async {
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  painter.paint(canvas, const Size(180, 160));
  final pic = rec.endRecording();
  final img = await pic.toImage(180, 160);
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
  test('CompositeBlousePainter reflects every individual layer change', () async {
    final baseFront = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
      ),
    );
    final diffFamily = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.peplum,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
      ),
    );
    final diffSleeve = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.full,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
      ),
    );
    final diffNeck = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.sweetheart,
        backNeckStyle: BasicNeckStyle.uDeep,
      ),
    );
    final diffCollar = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
        collarStyle: CollarStyle.peterPanRounded,
      ),
    );
    final diffPatch = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
        patchStyle: PatchStyle.model1VMedallion,
      ),
    );
    final diffColor = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
        baseColor: Color(0xFF8C2435),
      ),
    );
    final baseBack = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.back,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
      ),
    );
    final diffBackDrop = await _renderComposite(
      const CompositeBlousePainter(
        view: CompositeViewMode.back,
        family: BlouseFamily.threeDart,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.short,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: BasicNeckStyle.uDeep,
        backDropStyle: BackDropStyle.diamondWindow,
      ),
    );

    expect(_diffPixels(baseFront, diffFamily), greaterThan(500));
    expect(_diffPixels(baseFront, diffSleeve), greaterThan(300));
    expect(_diffPixels(baseFront, diffNeck), greaterThan(80));
    expect(_diffPixels(baseFront, diffCollar), greaterThan(150));
    expect(_diffPixels(baseFront, diffPatch), greaterThan(120));
    expect(_diffPixels(baseFront, diffColor), greaterThan(1500));
    expect(_diffPixels(baseBack, diffBackDrop), greaterThan(250));
  });

  test('Wave 1 parity: all key previously broken designs & all 195 options visibly change Live Blouse', () async {
    Future<Uint8List> front({
      BlouseFamily family = BlouseFamily.threeDart,
      BasicSleeveStyle sleeve = BasicSleeveStyle.basic,
      BasicNeckStyle neck = BasicNeckStyle.round,
      CollarStyle collar = CollarStyle.none,
      PatchStyle patch = PatchStyle.none,
    }) => _renderComposite(
      CompositeBlousePainter(
        view: CompositeViewMode.front,
        family: family,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: sleeve,
        frontNeckStyle: neck,
        backNeckStyle: BasicNeckStyle.uDeep,
        collarStyle: collar,
        patchStyle: patch,
      ),
    );

    Future<Uint8List> back({
      BlouseFamily family = BlouseFamily.threeDart,
      BasicNeckStyle backNeck = BasicNeckStyle.uDeep,
      BackDropStyle drop = BackDropStyle.none,
      PatchStyle patch = PatchStyle.none,
    }) => _renderComposite(
      CompositeBlousePainter(
        view: CompositeViewMode.back,
        family: family,
        opening: BlouseOpening.backOpen,
        hasPatti: true,
        sleeveStyle: BasicSleeveStyle.basic,
        frontNeckStyle: BasicNeckStyle.round,
        backNeckStyle: backNeck,
        backDropStyle: drop,
        patchStyle: patch,
      ),
    );

    final baseF = await front();
    final baseB = await back();

    // Explicit regression assertions for the exact bugs from user screenshots!
    expect(_diffPixels(baseF, await front(family: BlouseFamily.triPanelBustier)), greaterThan(80));
    expect(_diffPixels(baseF, await front(collar: CollarStyle.mandarinStand)), greaterThan(80));
    expect(_diffPixels(baseF, await front(sleeve: BasicSleeveStyle.plieguesAccordion)), greaterThan(200));
    expect(_diffPixels(baseB, await back(drop: BackDropStyle.keyholeDrop)), greaterThan(200));
    expect(_diffPixels(baseB, await back(patch: PatchStyle.hexagonHoneycombPatch)), greaterThan(100));
    expect(_diffPixels(baseF, await front(patch: PatchStyle.hexagonHoneycombPatch)), greaterThan(100));

    // Exhaustive sweep across ALL 27 bodies, 42 sleeves, 48 necks, 18 collars, 34 back drops & 26 patches
    for (final f in BlouseFamily.values) {
      if (f == BlouseFamily.threeDart) continue;
      expect(_diffPixels(baseF, await front(family: f)), greaterThan(15), reason: 'Body $f');
    }
    for (final s in BasicSleeveStyle.values) {
      if (s == BasicSleeveStyle.basic) continue;
      expect(_diffPixels(baseF, await front(sleeve: s)), greaterThan(20), reason: 'Sleeve $s');
    }
    for (final n in BasicNeckStyle.values) {
      if (n == BasicNeckStyle.round) continue;
      expect(_diffPixels(baseF, await front(neck: n)), greaterThan(15), reason: 'Front neck $n');
    }
    for (final c in CollarStyle.values) {
      if (c == CollarStyle.none) continue;
      expect(_diffPixels(baseF, await front(collar: c)), greaterThan(40), reason: 'Collar $c');
    }
    for (final d in BackDropStyle.values) {
      if (d == BackDropStyle.none) continue;
      expect(_diffPixels(baseB, await back(drop: d)), greaterThan(40), reason: 'BackDrop $d');
    }
    for (final p in PatchStyle.values) {
      if (p == PatchStyle.none) continue;
      expect(_diffPixels(baseF, await front(patch: p)), greaterThan(30), reason: 'Front Patch $p');
      expect(_diffPixels(baseB, await back(patch: p)), greaterThan(30), reason: 'Back Patch $p');
    }
  });

  testWidgets('StyleBuilder pins Live Blouse header and switches Front/Back/Both', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: StudioThemeId.royalGold.toThemeData(),
          home: const StyleBuilderScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LIVE BLOUSE'), findsOneWidget);
    expect(find.text('FRONT'), findsOneWidget);
    expect(find.text('BACK'), findsOneWidget);

    await tester.tap(find.text('Front'));
    await tester.pumpAndSettle();
    expect(find.text('FRONT'), findsOneWidget);
    expect(find.text('BACK'), findsNothing);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('BACK'), findsOneWidget);
    expect(find.text('FRONT'), findsNothing);
  });
}
