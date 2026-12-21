import 'package:meta/meta.dart';

import '../drafting/blouse/blouse_inputs.dart';

/// Top-level design catalog category (`6` categories = `195` designs).
enum CatalogCategory {
  blouses('Blouses'),
  sleeves('Sleeves'),
  necks('Necks'),
  collars('Collars'),
  backdrops('Back Drops'),
  patches('Patches');

  const CatalogCategory(this.label);
  final String label;
}

/// 3-tier parametric architecture classification.
enum CatalogTier {
  t1('T1', 'Parametric Block'),
  t2('T2', 'Parametric Modifier'),
  t3('T3', 'Overlay / Template');

  const CatalogTier(this.code, this.label);
  final String code;
  final String label;
}

/// Structured catalog entry shared by UI browsers, search filters, and guards.
@immutable
class CatalogItemMeta {
  const CatalogItemMeta({
    required this.id,
    required this.name,
    required this.category,
    required this.group,
    required this.tier,
    this.isSignature = false,
    this.difficulty = 'Intermediate',
    this.tags = const [],
    this.disablesSleeves = false,
    this.singleSleeveOnly = false,
    this.requiresPatti = false,
  });

  final String id;
  final String name;
  final CatalogCategory category;
  final String group;
  final CatalogTier tier;
  final bool isSignature;
  final String difficulty;
  final List<String> tags;
  final bool disablesSleeves;
  final bool singleSleeveOnly;
  final bool requiresPatti;
}

/// Compatibility & geometry guard helpers across the 195-item catalog.
class CatalogCompatibility {
  const CatalogCompatibility._();

  /// Returns `true` when [family] removes standard set-in armholes.
  static bool disablesSetInSleeves(BlouseFamily family) =>
      family == BlouseFamily.halterCholi || family == BlouseFamily.tubeStrapless;

  /// Returns `true` when [family] uses only one sleeve (left or right).
  static bool isSingleSleeveOnly(BlouseFamily family) =>
      family == BlouseFamily.oneShoulderAsymmetric;

  /// Returns `true` when [family] enforces an integrated midriff belt / patti.
  static bool requiresIntegratedBelt(BlouseFamily family) =>
      family == BlouseFamily.madrasiBelt ||
      family == BlouseFamily.katori ||
      family == BlouseFamily.doubleKatori ||
      family == BlouseFamily.sabyasachi ||
      family == BlouseFamily.doubleYokeKatori ||
      family == BlouseFamily.asymmetricPleatedSabyasachi ||
      family == BlouseFamily.lotusPanelPrincess;

  /// Returns `true` when [family] should be drafted on unfolded full width
  /// (never cut on fold).
  static bool isAsymmetricUnfolded(BlouseFamily family) =>
      family == BlouseFamily.angrakhaWrap ||
      family == BlouseFamily.oneShoulderAsymmetric;

  /// Returns `true` when [family] enforces boning channels on ASTM Layer 8.
  static bool usesBoningChannels(BlouseFamily family) =>
      family == BlouseFamily.corsetBustier ||
      family == BlouseFamily.tubeStrapless ||
      family == BlouseFamily.sculptedSweetheartBustier ||
      family == BlouseFamily.splitBackCorsetCholi;

  /// Safe effective sleeve after applying [family] armhole compatibility guards.
  static BasicSleeveStyle effectiveSleeve(
    BlouseFamily family,
    BasicSleeveStyle requested,
  ) {
    if (disablesSetInSleeves(family)) {
      if (requested == BasicSleeveStyle.sleeveless ||
          requested == BasicSleeveStyle.spaghettiStrap ||
          requested == BasicSleeveStyle.capeMiniCloak ||
          requested == BasicSleeveStyle.oneShoulderDrape) {
        return requested;
      }
      return BasicSleeveStyle.sleeveless;
    }
    return requested;
  }

  /// Returns `true` if [collar] is geometrically compatible with [family].
  static bool isCollarCompatible(BlouseFamily family, CollarStyle collar) {
    if (collar == CollarStyle.none) return true;
    if (family == BlouseFamily.halterCholi) {
      return collar == CollarStyle.halterTieBand;
    }
    if (family == BlouseFamily.tubeStrapless ||
        family == BlouseFamily.offShoulderBardot) {
      return false;
    }
    return true;
  }
}

/// Complete registry of all `195` catalog items (`27` + `42` + `48` + `18` + `34` + `26`).
final List<CatalogItemMeta> kMasterCatalogItems = List.unmodifiable([
  ...BlouseFamily.values.map(
    (f) => CatalogItemMeta(
      id: 'bl_${f.name}',
      name: f.label,
      category: CatalogCategory.blouses,
      group: _blouseGroup(f),
      tier: _blouseTier(f),
      isSignature: f.label.startsWith('★'),
      disablesSleeves: CatalogCompatibility.disablesSetInSleeves(f),
      singleSleeveOnly: CatalogCompatibility.isSingleSleeveOnly(f),
      requiresPatti: CatalogCompatibility.requiresIntegratedBelt(f),
    ),
  ),
  ...BasicSleeveStyle.values.map(
    (s) => CatalogItemMeta(
      id: 'slv_${s.name}',
      name: s.label,
      category: CatalogCategory.sleeves,
      group: _sleeveGroup(s),
      tier: s == BasicSleeveStyle.maggamFramedElbow
          ? CatalogTier.t3
          : _isSleeveT2(s)
              ? CatalogTier.t2
              : CatalogTier.t1,
    ),
  ),
  ...BasicNeckStyle.values.map(
    (n) => CatalogItemMeta(
      id: 'nck_${n.name}',
      name: n.label,
      category: CatalogCategory.necks,
      group: _neckGroup(n),
      tier: _isNeckT2(n) ? CatalogTier.t2 : CatalogTier.t1,
      isSignature: n.label.startsWith('★'),
    ),
  ),
  ...CollarStyle.values.where((c) => c != CollarStyle.none).map(
    (c) => CatalogItemMeta(
      id: 'col_${c.name}',
      name: c.label,
      category: CatalogCategory.collars,
      group: _collarGroup(c),
      tier: _isCollarT2(c) ? CatalogTier.t2 : CatalogTier.t1,
    ),
  ),
  ...BackDropStyle.values.where((b) => b != BackDropStyle.none).map(
    (b) => CatalogItemMeta(
      id: 'bdp_${b.name}',
      name: b.label,
      category: CatalogCategory.backdrops,
      group: _backdropGroup(b),
      tier: _isBackdropT2(b) ? CatalogTier.t2 : CatalogTier.t1,
      isSignature: b.label.startsWith('★'),
    ),
  ),
  ...PatchStyle.values.where((p) => p != PatchStyle.none).map(
    (p) => CatalogItemMeta(
      id: 'ptc_${p.name}',
      name: p.label,
      category: CatalogCategory.patches,
      group: _patchGroup(p),
      tier: (p == PatchStyle.contrastUpperYoke ||
              p == PatchStyle.contrastMidriffBelt ||
              p == PatchStyle.sideWingPanelPatch)
          ? CatalogTier.t2
          : CatalogTier.t3,
      isSignature: p.label.startsWith('★'),
    ),
  ),
]);

/// Returns all catalog entries in [category].
List<CatalogItemMeta> catalogItemsFor(CatalogCategory category) =>
    kMasterCatalogItems.where((e) => e.category == category).toList();

String _blouseGroup(BlouseFamily f) => switch (f) {
  BlouseFamily.threeDart ||
  BlouseFamily.fourDart ||
  BlouseFamily.crossCutThreeDart ||
  BlouseFamily.straightCutFourDart ||
  BlouseFamily.madrasiBelt ||
  BlouseFamily.keralaPlain => 'Classic Darted',
  BlouseFamily.princess ||
  BlouseFamily.shoulderPrincess ||
  BlouseFamily.katori ||
  BlouseFamily.doubleKatori ||
  BlouseFamily.sabyasachi ||
  BlouseFamily.triPanelBustier => 'Paneled / Cup',
  BlouseFamily.corsetBustier ||
  BlouseFamily.paddedBraCut ||
  BlouseFamily.angrakhaWrap ||
  BlouseFamily.tieBackCholi ||
  BlouseFamily.peplum ||
  BlouseFamily.longlineJacket => 'Structured / Heritage',
  BlouseFamily.halterCholi ||
  BlouseFamily.offShoulderBardot ||
  BlouseFamily.oneShoulderAsymmetric ||
  BlouseFamily.tubeStrapless => 'Modern / Fusion',
  _ => '★ Original Signatures',
};

CatalogTier _blouseTier(BlouseFamily f) => switch (f) {
  BlouseFamily.crossCutThreeDart ||
  BlouseFamily.straightCutFourDart ||
  BlouseFamily.keralaPlain ||
  BlouseFamily.paddedBraCut ||
  BlouseFamily.asymmetricPleatedSabyasachi => CatalogTier.t2,
  _ => CatalogTier.t1,
};

String _sleeveGroup(BasicSleeveStyle s) => switch (s) {
  BasicSleeveStyle.sleeveless ||
  BasicSleeveStyle.spaghettiStrap ||
  BasicSleeveStyle.cap ||
  BasicSleeveStyle.short ||
  BasicSleeveStyle.basic ||
  BasicSleeveStyle.elbow ||
  BasicSleeveStyle.threeQuarter ||
  BasicSleeveStyle.full => 'Classics & Lengths',
  BasicSleeveStyle.puff ||
  BasicSleeveStyle.elbowPuff ||
  BasicSleeveStyle.megaPuff ||
  BasicSleeveStyle.doublePuff ||
  BasicSleeveStyle.victorian ||
  BasicSleeveStyle.legOfMutton ||
  BasicSleeveStyle.juliet ||
  BasicSleeveStyle.balloonBulb ||
  BasicSleeveStyle.lantern => 'Puffs & Victorian',
  BasicSleeveStyle.plieguesAccordion ||
  BasicSleeveStyle.boxPleatCap ||
  BasicSleeveStyle.shirtCuffed ||
  BasicSleeveStyle.gauntletForearm ||
  BasicSleeveStyle.bowTieCuff ||
  BasicSleeveStyle.smockedElastic => 'Pleated & Cuffed',
  BasicSleeveStyle.bell ||
  BasicSleeveStyle.elbowBell ||
  BasicSleeveStyle.doubleTieredBell ||
  BasicSleeveStyle.umbrellaCircular ||
  BasicSleeveStyle.angel ||
  BasicSleeveStyle.flutterButterfly ||
  BasicSleeveStyle.singleRuffleFrill ||
  BasicSleeveStyle.doubleMultiTierRuffle => 'Flared & Layered',
  BasicSleeveStyle.petal ||
  BasicSleeveStyle.tulip ||
  BasicSleeveStyle.coldShoulder ||
  BasicSleeveStyle.slitOpenForearm ||
  BasicSleeveStyle.keyholeSleeve ||
  BasicSleeveStyle.oneShoulderDrape ||
  BasicSleeveStyle.maggamFramedElbow => 'Cutout & Overlap',
  _ => 'Draped & Fusion',
};

bool _isSleeveT2(BasicSleeveStyle s) => switch (s) {
  BasicSleeveStyle.elbowPuff ||
  BasicSleeveStyle.megaPuff ||
  BasicSleeveStyle.boxPleatCap ||
  BasicSleeveStyle.bowTieCuff ||
  BasicSleeveStyle.smockedElastic ||
  BasicSleeveStyle.elbowBell ||
  BasicSleeveStyle.doubleTieredBell ||
  BasicSleeveStyle.singleRuffleFrill ||
  BasicSleeveStyle.doubleMultiTierRuffle ||
  BasicSleeveStyle.slitOpenForearm ||
  BasicSleeveStyle.keyholeSleeve => true,
  _ => false,
};

String _neckGroup(BasicNeckStyle n) => switch (n) {
  BasicNeckStyle.round ||
  BasicNeckStyle.uDeep ||
  BasicNeckStyle.wideU ||
  BasicNeckStyle.scoop ||
  BasicNeckStyle.jewelCrew ||
  BasicNeckStyle.boat ||
  BasicNeckStyle.close ||
  BasicNeckStyle.vNeck ||
  BasicNeckStyle.curvedV => 'Classic',
  BasicNeckStyle.square ||
  BasicNeckStyle.wideSquare ||
  BasicNeckStyle.roundSquare ||
  BasicNeckStyle.pentagon ||
  BasicNeckStyle.hexagonDiamond ||
  BasicNeckStyle.glass ||
  BasicNeckStyle.trapezoid ||
  BasicNeckStyle.invertedV => 'Square & Angular',
  BasicNeckStyle.sweetheart ||
  BasicNeckStyle.deepSweetheart ||
  BasicNeckStyle.threePointCurve ||
  BasicNeckStyle.plungeV ||
  BasicNeckStyle.scallopedRound ||
  BasicNeckStyle.scallopedSweetheart => 'Sweetheart & Romantic',
  BasicNeckStyle.potClassic ||
  BasicNeckStyle.matka ||
  BasicNeckStyle.potTearPoint ||
  BasicNeckStyle.potDiamondDrop ||
  BasicNeckStyle.potPointedBase ||
  BasicNeckStyle.potBellTriangle ||
  BasicNeckStyle.potDomeSquare ||
  BasicNeckStyle.potScallopedBase => 'Pot / Matka',
  BasicNeckStyle.pan ||
  BasicNeckStyle.doublePaan ||
  BasicNeckStyle.lotusPetal ||
  BasicNeckStyle.templeGopuram ||
  BasicNeckStyle.chokerHighBand ||
  BasicNeckStyle.cowlDraped ||
  BasicNeckStyle.asymmetricDiagonal => 'Leaf & Heritage',
  BasicNeckStyle.keyhole ||
  BasicNeckStyle.keyholeRound ||
  BasicNeckStyle.halterTaper ||
  BasicNeckStyle.offShoulderStraight ||
  BasicNeckStyle.queenAnneFramed => 'Keyhole & Fusion',
  _ => '★ Original Signatures',
};

bool _isNeckT2(BasicNeckStyle n) => switch (n) {
  BasicNeckStyle.wideU ||
  BasicNeckStyle.scoop ||
  BasicNeckStyle.jewelCrew ||
  BasicNeckStyle.wideSquare ||
  BasicNeckStyle.trapezoid ||
  BasicNeckStyle.invertedV ||
  BasicNeckStyle.deepSweetheart ||
  BasicNeckStyle.plungeV ||
  BasicNeckStyle.scallopedRound ||
  BasicNeckStyle.scallopedSweetheart ||
  BasicNeckStyle.potTearPoint ||
  BasicNeckStyle.potDiamondDrop ||
  BasicNeckStyle.potPointedBase ||
  BasicNeckStyle.potBellTriangle ||
  BasicNeckStyle.potDomeSquare ||
  BasicNeckStyle.potScallopedBase ||
  BasicNeckStyle.doublePaan ||
  BasicNeckStyle.keyholeRound ||
  BasicNeckStyle.crownScallop ||
  BasicNeckStyle.ribbonPinch ||
  BasicNeckStyle.origamiVFold => true,
  _ => false,
};

String _collarGroup(CollarStyle c) => switch (c) {
  CollarStyle.mandarinStand ||
  CollarStyle.nehruSplit ||
  CollarStyle.bandhgalaClosed ||
  CollarStyle.highTurtleMock ||
  CollarStyle.queenAnneStand => 'Stand Collars',
  CollarStyle.classicShirtPoint ||
  CollarStyle.cutawaySpreadShirt => 'Folded / Shirt',
  CollarStyle.peterPanRounded ||
  CollarStyle.flatBoatBand ||
  CollarStyle.scallopedFlat ||
  CollarStyle.capeletOverlay => 'Flat Collars',
  CollarStyle.shawlRoll ||
  CollarStyle.notchedLapel ||
  CollarStyle.peakedLapel => 'Rolled / Lapel',
  _ => 'Tie & Draped',
};

bool _isCollarT2(CollarStyle c) => switch (c) {
  CollarStyle.nehruSplit ||
  CollarStyle.cutawaySpreadShirt ||
  CollarStyle.flatBoatBand ||
  CollarStyle.highTurtleMock ||
  CollarStyle.peakedLapel ||
  CollarStyle.jabotRuffleCollar ||
  CollarStyle.scallopedFlat ||
  CollarStyle.asymmetricWrapCollar => true,
  _ => false,
};

String _backdropGroup(BackDropStyle b) => switch (b) {
  BackDropStyle.keyholeDrop ||
  BackDropStyle.doubleKeyhole ||
  BackDropStyle.tripleStackedDrop ||
  BackDropStyle.teardropBack ||
  BackDropStyle.diamondWindow ||
  BackDropStyle.heartCutout ||
  BackDropStyle.squareJharokhaWindow ||
  BackDropStyle.roundMoonWindow ||
  BackDropStyle.butterflyTwinWings ||
  BackDropStyle.lotusBackCutout ||
  BackDropStyle.peacockArch ||
  BackDropStyle.swanCurve ||
  BackDropStyle.starSunburst ||
  BackDropStyle.infinityFigure8 => 'Cutout Shapes',
  BackDropStyle.classicDoriLatkan ||
  BackDropStyle.doubleDoriTie ||
  BackDropStyle.crissCrossLattice ||
  BackDropStyle.strappyHorizontalBars ||
  BackDropStyle.singleBowNape ||
  BackDropStyle.oversizedStatementBow ||
  BackDropStyle.potliButtonLoop ||
  BackDropStyle.corsetLaceUp ||
  BackDropStyle.invisibleSideZipClosed ||
  BackDropStyle.hookEyeOpen => 'Straps & Closures',
  BackDropStyle.sheerNetIllusion ||
  BackDropStyle.vFrameMesh ||
  BackDropStyle.scallopedBorderOpen ||
  BackDropStyle.splitEnvelopeOverlap ||
  BackDropStyle.keyholePotliSpine => 'Illusion & Layered',
  _ => '★ Original Signatures',
};

bool _isBackdropT2(BackDropStyle b) => switch (b) {
  BackDropStyle.doubleKeyhole ||
  BackDropStyle.tripleStackedDrop ||
  BackDropStyle.swanCurve ||
  BackDropStyle.infinityFigure8 ||
  BackDropStyle.doubleDoriTie ||
  BackDropStyle.strappyHorizontalBars ||
  BackDropStyle.singleBowNape ||
  BackDropStyle.invisibleSideZipClosed ||
  BackDropStyle.vFrameMesh ||
  BackDropStyle.scallopedBorderOpen ||
  BackDropStyle.keyholePotliSpine ||
  BackDropStyle.twinPetalDrop ||
  BackDropStyle.chevronStrappy => true,
  _ => false,
};

String _patchGroup(PatchStyle p) => switch (p) {
  PatchStyle.model1VMedallion ||
  PatchStyle.model2CradleArch ||
  PatchStyle.pipedNeckBand ||
  PatchStyle.doublePipingTrim ||
  PatchStyle.scallopedBorderPatch ||
  PatchStyle.templeGopuramPatch ||
  PatchStyle.contrastUCollarPatch => 'Neck Frame & Trim',
  PatchStyle.contrastUpperYoke ||
  PatchStyle.contrastMidriffBelt ||
  PatchStyle.sideWingPanelPatch ||
  PatchStyle.chevronVStripPatch ||
  PatchStyle.diamondMosaicPatch ||
  PatchStyle.hexagonHoneycombPatch ||
  PatchStyle.verticalSpinePanel => 'Yoke & Contrast',
  PatchStyle.maggamAariFrame ||
  PatchStyle.mirrorAblaClusterBorder ||
  PatchStyle.zariWovenKathBorder ||
  PatchStyle.cutworkLaceInsert ||
  PatchStyle.pleatedFanInsert ||
  PatchStyle.ruffleEdgeTrim => 'Embellishment Frame',
  _ => 'Back Feature & Signatures',
};
