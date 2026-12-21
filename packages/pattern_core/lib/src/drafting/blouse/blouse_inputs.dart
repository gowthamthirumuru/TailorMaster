import 'package:meta/meta.dart';

import '../../data/fit_presets.dart';
import '../../data/standard_blouse_sizes.dart';
import '../../ir/annotations.dart';
import '../../math/units.dart';

/// Blouse construction family supported by the parametric drafting engine
/// (`27` total: `22` market families + `5` ★ original TailorMaster signatures).
enum BlouseFamily {
  threeDart(label: '3-Dart Basic'),
  fourDart(label: '4-Dart Fitted'),
  princess(label: 'Princess Cut'),
  katori(label: 'Katori'),
  sabyasachi(label: 'Sabyasachi'),
  crossCutThreeDart(label: 'Cross-Cut 3-Dart (45° Bias)'),
  straightCutFourDart(label: 'Straight-Cut 4-Dart'),
  madrasiBelt(label: 'Madrasi Belt Blouse'),
  keralaPlain(label: 'Kerala Traditional Plain'),
  shoulderPrincess(label: 'Shoulder Princess Cut'),
  doubleKatori(label: 'Double Katori (2-Piece Cup)'),
  triPanelBustier(label: 'Tri-Panel Bustier'),
  corsetBustier(label: 'Corset / Boned Bustier'),
  paddedBraCut(label: 'Padded Bra-Cut'),
  angrakhaWrap(label: 'Angrakha Wrap'),
  tieBackCholi(label: 'Tie-Back Choli'),
  peplum(label: 'Peplum Blouse'),
  longlineJacket(label: 'Longline / Crop Jacket'),
  halterCholi(label: 'Halter Choli'),
  offShoulderBardot(label: 'Off-Shoulder / Bardot'),
  oneShoulderAsymmetric(label: 'One-Shoulder Asymmetric'),
  tubeStrapless(label: 'Tube / Strapless'),
  lotusPanelPrincess(label: '★ Lotus Panel Princess'),
  doubleYokeKatori(label: '★ Double-Yoke Katori'),
  sculptedSweetheartBustier(label: '★ Sculpted Sweetheart Bustier'),
  asymmetricPleatedSabyasachi(label: '★ Asymmetric Pleated Sabyasachi'),
  splitBackCorsetCholi(label: '★ Split-Back Corset Choli');

  const BlouseFamily({required this.label});
  final String label;
}

/// Placket opening placement (`FO` = Front Open, `BO` = Back Open).
enum BlouseOpening {
  frontOpen(code: 'FO', label: 'Front Open'),
  backOpen(code: 'BO', label: 'Back Open');

  const BlouseOpening({required this.code, required this.label});
  final String code;
  final String label;
}

/// Shoulder seam slope preset.
enum ShoulderShape {
  straight(label: 'Straight', slopeIn: 0.0),
  slopedHalf(label: 'Sloped 0.5"', slopeIn: 0.5),
  slopedThreeQuarter(label: 'Sloped 0.75"', slopeIn: 0.75);

  const ShoulderShape({required this.label, required this.slopeIn});
  final String label;
  final double slopeIn;

  double get slopeMm => inchToMm(slopeIn);
}

/// Sleeve length & model styles supported by the parametric sleeve engine
/// (`42` total across 6 design groups).
enum BasicSleeveStyle {
  cap(label: 'Cap Sleeve', defaultLengthIn: 3.5),
  short(label: 'Short Sleeve', defaultLengthIn: 5.0),
  basic(label: 'Basic Sleeve', defaultLengthIn: null),
  elbow(label: 'Elbow Sleeve', defaultLengthIn: 10.5),
  threeQuarter(label: '3/4th Sleeve', defaultLengthIn: 16.0),
  full(label: 'Full Sleeve', defaultLengthIn: 21.5),
  puff(label: 'Puff Sleeve', defaultLengthIn: 7.5),
  bell(label: 'Bell Sleeve', defaultLengthIn: 11.5),
  bishop(label: 'Bishop Sleeve', defaultLengthIn: 19.5),
  angel(label: 'Angel Sleeve', defaultLengthIn: 6.5),
  sleeveless(label: 'Sleeveless', defaultLengthIn: 0.0),
  spaghettiStrap(label: 'Spaghetti Strap', defaultLengthIn: 0.0),
  elbowPuff(label: 'Elbow Puff', defaultLengthIn: 11.0),
  megaPuff(label: 'Mega Puff', defaultLengthIn: 8.5),
  doublePuff(label: 'Double Puff', defaultLengthIn: 13.5),
  victorian(label: 'Victorian Sleeve', defaultLengthIn: 21.5),
  legOfMutton(label: 'Leg-of-Mutton (Gigot)', defaultLengthIn: 19.0),
  juliet(label: 'Juliet Sleeve', defaultLengthIn: 21.0),
  balloonBulb(label: 'Balloon (Bulb)', defaultLengthIn: 13.0),
  lantern(label: 'Lantern Sleeve', defaultLengthIn: 15.0),
  plieguesAccordion(label: 'Pliegues (Accordion)', defaultLengthIn: 20.5),
  boxPleatCap(label: 'Box-Pleat Cap', defaultLengthIn: 4.5),
  shirtCuffed(label: 'Shirt-Cuffed Sleeve', defaultLengthIn: 21.0),
  gauntletForearm(label: 'Gauntlet Forearm', defaultLengthIn: 21.5),
  bowTieCuff(label: 'Bow Tie-Cuff', defaultLengthIn: 11.5),
  smockedElastic(label: 'Smocked Elastic', defaultLengthIn: 11.5),
  elbowBell(label: 'Elbow Bell', defaultLengthIn: 15.5),
  doubleTieredBell(label: 'Double-Tiered Bell', defaultLengthIn: 14.5),
  umbrellaCircular(label: 'Umbrella / Circular', defaultLengthIn: 11.0),
  flutterButterfly(label: 'Flutter / Butterfly', defaultLengthIn: 4.25),
  singleRuffleFrill(label: 'Single Ruffle / Frill', defaultLengthIn: 7.0),
  doubleMultiTierRuffle(label: 'Double / Multi-Tier Ruffle', defaultLengthIn: 9.0),
  petal(label: 'Petal Sleeve', defaultLengthIn: 5.5),
  tulip(label: 'Tulip Sleeve', defaultLengthIn: 8.5),
  coldShoulder(label: 'Cold Shoulder', defaultLengthIn: 10.5),
  slitOpenForearm(label: 'Slit / Open Forearm', defaultLengthIn: 18.0),
  keyholeSleeve(label: 'Keyhole Sleeve', defaultLengthIn: 10.5),
  oneShoulderDrape(label: 'One-Shoulder Drape', defaultLengthIn: 26.0),
  maggamFramedElbow(label: 'Maggam-Framed Elbow', defaultLengthIn: 11.0),
  capeMiniCloak(label: 'Cape / Mini-Cloak', defaultLengthIn: 12.5),
  dolmanBatwing(label: 'Dolman / Batwing', defaultLengthIn: 16.5),
  kimonoRaglan(label: 'Kimono / Raglan', defaultLengthIn: 16.0);

  const BasicSleeveStyle({required this.label, required this.defaultLengthIn});
  final String label;
  final double? defaultLengthIn;
}

/// Front/back neckline shapes supported by the parametric neck generator
/// (`48` total across 7 design groups, incl. `Pot Neck 1..6` + `5` ★ signatures).
enum BasicNeckStyle {
  round(label: 'Round Neck'),
  uDeep(label: 'Deep U Neck'),
  vNeck(label: 'V Neck'),
  curvedV(label: 'Curved V Neck'),
  square(label: 'Square Neck'),
  roundSquare(label: 'Round Square'),
  boat(label: 'Boat Neck'),
  close(label: 'Close Neck'),
  sweetheart(label: 'Sweetheart'),
  matka(label: 'Matka / Pot'),
  pan(label: 'Paan / Betel Leaf'),
  pentagon(label: 'Pentagon'),
  glass(label: 'Glass Neck'),
  keyhole(label: 'Keyhole Teardrop'),
  wideU(label: 'Wide U Neck'),
  scoop(label: 'Scoop Neck'),
  jewelCrew(label: 'Jewel / Crew Neck'),
  wideSquare(label: 'Wide Square Neck'),
  hexagonDiamond(label: 'Hexagon / Diamond'),
  trapezoid(label: 'Trapezoid Neck'),
  invertedV(label: 'Inverted V Neck'),
  deepSweetheart(label: 'Deep Sweetheart'),
  threePointCurve(label: '3-Point Curve (Queen Anne)'),
  plungeV(label: 'Plunge V Neck'),
  scallopedRound(label: 'Scalloped Round'),
  scallopedSweetheart(label: 'Scalloped Sweetheart'),
  potClassic(label: 'Pot Classic'),
  potTearPoint(label: 'Pot Neck 1 (Tear-Point)'),
  potDiamondDrop(label: 'Pot Neck 2 (Diamond-Drop)'),
  potPointedBase(label: 'Pot Neck 3 (Pointed-Base)'),
  potBellTriangle(label: 'Pot Neck 4 (Bell / Triangle)'),
  potDomeSquare(label: 'Pot Neck 5 (Dome / Square)'),
  potScallopedBase(label: 'Pot Neck 6 (Scalloped-Base)'),
  doublePaan(label: 'Double Paan'),
  lotusPetal(label: 'Lotus Petal'),
  templeGopuram(label: 'Temple Gopuram'),
  chokerHighBand(label: 'Choker / High Band'),
  cowlDraped(label: 'Cowl / Draped'),
  asymmetricDiagonal(label: 'Asymmetric Diagonal'),
  keyholeRound(label: 'Keyhole Round'),
  halterTaper(label: 'Halter Taper'),
  offShoulderStraight(label: 'Off-Shoulder Straight'),
  queenAnneFramed(label: 'Queen Anne Framed'),
  kiteArch(label: '★ Kite Arch'),
  crownScallop(label: '★ Crown Scallop'),
  ribbonPinch(label: '★ Ribbon Pinch'),
  crescentSplit(label: '★ Crescent Split'),
  origamiVFold(label: '★ Origami V-Fold');

  const BasicNeckStyle({required this.label});
  final String label;
}

/// Parametric Collar styles (`none` + `18` catalog collars).
enum CollarStyle {
  none(label: 'No Collar'),
  mandarinStand(label: 'Mandarin / Stand (1")'),
  nehruSplit(label: 'Nehru Split Collar'),
  bandhgalaClosed(label: 'Bandhgala Closed'),
  classicShirtPoint(label: 'Classic Shirt (Point)'),
  cutawaySpreadShirt(label: 'Cutaway / Spread Shirt'),
  peterPanRounded(label: 'Peter Pan (Rounded)'),
  flatBoatBand(label: 'Flat Boat Band'),
  highTurtleMock(label: 'High Turtle / Mock'),
  shawlRoll(label: 'Shawl Roll Collar'),
  notchedLapel(label: 'Notched Lapel'),
  peakedLapel(label: 'Peaked Lapel'),
  queenAnneStand(label: 'Queen Anne Stand'),
  halterTieBand(label: 'Halter Tie Band'),
  pussyBowTieNeck(label: 'Pussy Bow / Tie-Neck'),
  jabotRuffleCollar(label: 'Jabot / Ruffle Collar'),
  scallopedFlat(label: 'Scalloped Flat Collar'),
  capeletOverlay(label: 'Capelet Overlay'),
  asymmetricWrapCollar(label: 'Asymmetric Wrap Collar');

  const CollarStyle({required this.label});
  final String label;
}

/// Back Drop, Cutout & Closure styles (`none` + `34` catalog designs).
enum BackDropStyle {
  none(label: 'None (Standard Back)'),
  keyholeDrop(label: 'Keyhole Drop'),
  doubleKeyhole(label: 'Double Keyhole'),
  tripleStackedDrop(label: 'Triple Stacked Drop'),
  teardropBack(label: 'Teardrop Back'),
  diamondWindow(label: 'Diamond Window'),
  heartCutout(label: 'Heart Cutout'),
  squareJharokhaWindow(label: 'Square Jharokha Window'),
  roundMoonWindow(label: 'Round Moon Window'),
  butterflyTwinWings(label: 'Butterfly Twin Wings'),
  lotusBackCutout(label: 'Lotus Back Cutout'),
  peacockArch(label: 'Peacock Arch'),
  swanCurve(label: 'Swan Curve'),
  starSunburst(label: 'Star / Sunburst'),
  infinityFigure8(label: 'Infinity / Figure-8'),
  classicDoriLatkan(label: 'Classic Dori + Latkan'),
  doubleDoriTie(label: 'Double Dori Tie'),
  crissCrossLattice(label: 'Criss-Cross Lattice'),
  strappyHorizontalBars(label: 'Strappy Horizontal Bars'),
  singleBowNape(label: 'Single Bow Nape'),
  oversizedStatementBow(label: 'Oversized Statement Bow'),
  potliButtonLoop(label: 'Potli Button Loop'),
  corsetLaceUp(label: 'Corset Lace-Up'),
  invisibleSideZipClosed(label: 'Invisible Side-Zip Closed'),
  hookEyeOpen(label: 'Hook & Eye Open'),
  sheerNetIllusion(label: 'Sheer Net Illusion'),
  vFrameMesh(label: 'V-Frame Mesh'),
  scallopedBorderOpen(label: 'Scalloped Border Open'),
  splitEnvelopeOverlap(label: 'Split Envelope Overlap'),
  keyholePotliSpine(label: 'Keyhole + Potli Spine'),
  archBridgeWindow(label: '★ Arch Bridge Window'),
  twinPetalDrop(label: '★ Twin Petal Drop'),
  chevronStrappy(label: '★ Chevron Strappy'),
  mandalaHalfCut(label: '★ Mandala Half-Cut'),
  ribbonCorsetSpine(label: '★ Ribbon Corset Spine');

  const BackDropStyle({required this.label});
  final String label;
}

/// Patch, Yoke & Border Panel styles (`none` + `26` catalog designs).
enum PatchStyle {
  none(label: 'No Patch / Trim'),
  model1VMedallion(label: 'Patch Model 1 (V-Medallion)'),
  model2CradleArch(label: 'Patch Model 2 (Cradle Arch)'),
  pipedNeckBand(label: 'Piped Neck Band'),
  doublePipingTrim(label: 'Double Piping Trim'),
  scallopedBorderPatch(label: 'Scalloped Border Patch'),
  templeGopuramPatch(label: 'Temple Gopuram Patch'),
  contrastUCollarPatch(label: 'Contrast U-Collar Patch'),
  contrastUpperYoke(label: 'Contrast Upper Yoke'),
  contrastMidriffBelt(label: 'Contrast Midriff Belt'),
  sideWingPanelPatch(label: 'Side-Wing Panel Patch'),
  chevronVStripPatch(label: 'Chevron / V-Strip Patch'),
  diamondMosaicPatch(label: 'Diamond Mosaic Patch'),
  hexagonHoneycombPatch(label: 'Hexagon Honeycomb Patch'),
  verticalSpinePanel(label: 'Vertical Spine Panel'),
  maggamAariFrame(label: 'Maggam / Aari Frame'),
  mirrorAblaClusterBorder(label: 'Mirror / Abla Cluster Border'),
  zariWovenKathBorder(label: 'Zari Woven Kath Border'),
  cutworkLaceInsert(label: 'Cutwork Lace Insert'),
  pleatedFanInsert(label: 'Pleated Fan Insert'),
  ruffleEdgeTrim(label: 'Ruffle Edge Trim'),
  teardropCenterMedallion(label: 'Teardrop Center Medallion'),
  lotusAppliqueBack(label: 'Lotus Appliqué Back'),
  peacockCrestFrame(label: 'Peacock Crest Frame'),
  tasselLatkanAnchorTab(label: 'Tassel / Latkan Anchor Tab'),
  twinShoulderEpaulettes(label: 'Twin Shoulder Epaulettes'),
  dualToneSignatureFrame(label: '★ Dual-Tone Signature Frame');

  const PatchStyle({required this.label});
  final String label;
}

/// All fine-tuning customization parameters (matching & upgrading the Gen 1
/// 16-field Customization Form with unclipped names and clear toggles).
@immutable
class BlouseCustomization {
  const BlouseCustomization({
    this.frontDartDistanceMm,
    this.middleDartHeightMm,
    this.middleDartHalfWidthMm,
    this.frontNeckBroadMm,
    this.backNeckBroadMm,
    this.frontHookSideHeightMm,
    this.pattiHookSideHeightMm,
    this.pattiStitchSideHeightMm,
    this.sideSeamMm,
    this.hookSeamMm,
    this.topMarginMm,
    this.bottomMarginMm,
    this.armStitchHeightMm,
    this.shoulderShape = ShoulderShape.straight,
    this.includeFrontSeamAllowance = true,
    this.includeBackSeamAllowance = true,
    this.paddedCups = false,
    this.cutGrain = GrainType.straight,
  });

  final double? frontDartDistanceMm;
  final double? middleDartHeightMm;
  final double? middleDartHalfWidthMm;
  final double? frontNeckBroadMm;
  final double? backNeckBroadMm;
  final double? frontHookSideHeightMm;
  final double? pattiHookSideHeightMm;
  final double? pattiStitchSideHeightMm;
  final double? sideSeamMm;
  final double? hookSeamMm;
  final double? topMarginMm;
  final double? bottomMarginMm;
  final double? armStitchHeightMm;
  final ShoulderShape shoulderShape;
  final bool includeFrontSeamAllowance;
  final bool includeBackSeamAllowance;
  final bool paddedCups;
  final GrainType cutGrain;

  BlouseCustomization copyWith({
    double? frontDartDistanceMm,
    double? middleDartHeightMm,
    double? middleDartHalfWidthMm,
    double? frontNeckBroadMm,
    double? backNeckBroadMm,
    double? frontHookSideHeightMm,
    double? pattiHookSideHeightMm,
    double? pattiStitchSideHeightMm,
    double? sideSeamMm,
    double? hookSeamMm,
    double? topMarginMm,
    double? bottomMarginMm,
    double? armStitchHeightMm,
    ShoulderShape? shoulderShape,
    bool? includeFrontSeamAllowance,
    bool? includeBackSeamAllowance,
    bool? paddedCups,
    GrainType? cutGrain,
  }) => BlouseCustomization(
    frontDartDistanceMm: frontDartDistanceMm ?? this.frontDartDistanceMm,
    middleDartHeightMm: middleDartHeightMm ?? this.middleDartHeightMm,
    middleDartHalfWidthMm: middleDartHalfWidthMm ?? this.middleDartHalfWidthMm,
    frontNeckBroadMm: frontNeckBroadMm ?? this.frontNeckBroadMm,
    backNeckBroadMm: backNeckBroadMm ?? this.backNeckBroadMm,
    frontHookSideHeightMm: frontHookSideHeightMm ?? this.frontHookSideHeightMm,
    pattiHookSideHeightMm: pattiHookSideHeightMm ?? this.pattiHookSideHeightMm,
    pattiStitchSideHeightMm:
        pattiStitchSideHeightMm ?? this.pattiStitchSideHeightMm,
    sideSeamMm: sideSeamMm ?? this.sideSeamMm,
    hookSeamMm: hookSeamMm ?? this.hookSeamMm,
    topMarginMm: topMarginMm ?? this.topMarginMm,
    bottomMarginMm: bottomMarginMm ?? this.bottomMarginMm,
    armStitchHeightMm: armStitchHeightMm ?? this.armStitchHeightMm,
    shoulderShape: shoulderShape ?? this.shoulderShape,
    includeFrontSeamAllowance:
        includeFrontSeamAllowance ?? this.includeFrontSeamAllowance,
    includeBackSeamAllowance:
        includeBackSeamAllowance ?? this.includeBackSeamAllowance,
    paddedCups: paddedCups ?? this.paddedCups,
    cutGrain: cutGrain ?? this.cutGrain,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BlouseCustomization &&
          frontDartDistanceMm == other.frontDartDistanceMm &&
          middleDartHeightMm == other.middleDartHeightMm &&
          middleDartHalfWidthMm == other.middleDartHalfWidthMm &&
          frontNeckBroadMm == other.frontNeckBroadMm &&
          backNeckBroadMm == other.backNeckBroadMm &&
          frontHookSideHeightMm == other.frontHookSideHeightMm &&
          pattiHookSideHeightMm == other.pattiHookSideHeightMm &&
          pattiStitchSideHeightMm == other.pattiStitchSideHeightMm &&
          sideSeamMm == other.sideSeamMm &&
          hookSeamMm == other.hookSeamMm &&
          topMarginMm == other.topMarginMm &&
          bottomMarginMm == other.bottomMarginMm &&
          armStitchHeightMm == other.armStitchHeightMm &&
          shoulderShape == other.shoulderShape &&
          includeFrontSeamAllowance == other.includeFrontSeamAllowance &&
          includeBackSeamAllowance == other.includeBackSeamAllowance &&
          paddedCups == other.paddedCups &&
          cutGrain == other.cutGrain;

  @override
  int get hashCode => Object.hashAll([
    frontDartDistanceMm,
    middleDartHeightMm,
    middleDartHalfWidthMm,
    frontNeckBroadMm,
    backNeckBroadMm,
    frontHookSideHeightMm,
    pattiHookSideHeightMm,
    pattiStitchSideHeightMm,
    sideSeamMm,
    hookSeamMm,
    topMarginMm,
    bottomMarginMm,
    armStitchHeightMm,
    shoulderShape,
    includeFrontSeamAllowance,
    includeBackSeamAllowance,
    paddedCups,
    cutGrain,
  ]);
}

/// Complete input specification handed to the drafting engine.
@immutable
class BlouseDraftRequest {
  const BlouseDraftRequest({
    required this.id,
    required this.measurements,
    this.title,
    this.family = BlouseFamily.threeDart,
    this.opening = BlouseOpening.backOpen,
    this.hasPatti = true,
    this.sleeveStyle = BasicSleeveStyle.basic,
    this.frontNeckStyle = BasicNeckStyle.round,
    this.backNeckStyle = BasicNeckStyle.uDeep,
    this.collarStyle = CollarStyle.none,
    this.backDropStyle = BackDropStyle.none,
    this.patchStyle = PatchStyle.none,
    this.peplumLengthMm,
    this.jacketExtensionMm,
    this.customization = const BlouseCustomization(),
    this.fitPreset = FitPreset.standardBalanced,
  });

  final String id;
  final String? title;
  final BlouseMeasurements measurements;
  final BlouseFamily family;
  final BlouseOpening opening;
  final bool hasPatti;
  final BasicSleeveStyle sleeveStyle;
  final BasicNeckStyle frontNeckStyle;
  final BasicNeckStyle backNeckStyle;
  final CollarStyle collarStyle;
  final BackDropStyle backDropStyle;
  final PatchStyle patchStyle;
  final double? peplumLengthMm;
  final double? jacketExtensionMm;
  final BlouseCustomization customization;
  final FitPreset fitPreset;

  String get templateId {
    final patti = hasPatti ? 'wp' : 'wop';
    return 'blouse.${family.name}.${opening.code.toLowerCase()}.$patti';
  }

  String get displayTitle {
    if (title != null && title!.trim().isNotEmpty) return title!;
    final pattiLabel = hasPatti ? 'With Patti' : 'Without Patti';
    return '${family.label} · ${opening.label} · $pattiLabel';
  }
}
