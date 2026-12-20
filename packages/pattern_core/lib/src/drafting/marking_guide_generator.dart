import '../ir/annotations.dart';
import '../ir/contour_path.dart';
import '../ir/marking_step.dart';
import '../ir/pattern_document.dart';
import '../math/units.dart';
import '../math/vec2.dart';

/// Generates ordered chalk-marking instructions directly from a drafted
/// [PatternDocument] so anyone with a phone, measuring tape, and chalk can
/// transfer the exact pattern onto folded cloth or paper with zero hardware.
List<MarkingStep> generateMarkingSteps(
  PatternDocument doc, {
  DisplayUnit unit = DisplayUnit.inches,
}) {
  final steps = <MarkingStep>[];
  final m = doc.computedMetricsMm;
  String fmt(double mm) => formatMeasurement(mm, unit);

  for (final piece in doc.pieces) {
    final box = piece.boundingBox();
    final bl = Vec2(box.minX, box.minY);
    final tl = Vec2(box.minX, box.maxY);
    final br = Vec2(box.maxX, box.minY);

    switch (piece.id) {
      case 'back':
        final halfSh = m['effectiveHalfShoulder'] ?? box.width * 0.5;
        final shRed = m['shoulderReduction'] ?? 0.0;
        final armH = m['armholeHeight'] ?? box.height * 0.38;
        final neckTop = piece.anchors['neckTop']?.position ?? tl;
        final shTip = piece.anchors['shoulderTip']?.position ?? tl;
        final underarm = piece.anchors['underarm']?.position ?? br;

        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: piece.isCutOnFold
                ? 'Fold cloth & align Center Back'
                : 'Mark Center Back placket edge',
            instruction: piece.isCutOnFold
                ? 'Pre-shrink 2×2 Rubia lining (asthar) first. Fold lengthwise '
                      'and place the left vertical edge (A) along the FOLD.'
                : 'Leave hook/eye placket allowance along the left vertical '
                      'edge (A) before marking the center-back seam.',
            referenceAnchor: 'A',
            highlightPath: ContourPath.fromPoints([bl, tl]),
            highlightPoint: bl,
            tip:
                'Cut lining first, verify symmetry, then trace onto main fabric.',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Mark Full Back Length',
            instruction:
                'Measure ${fmt(box.height)} UP from bottom-left (A) to top '
                'corner (B) including top & bottom seam margins.',
            referenceAnchor: 'A',
            targetAnchor: 'B',
            dimensionMm: box.height,
            highlightPath: ContourPath.fromPoints([bl, tl]),
            highlightPoint: tl,
          ),
          MarkingStep(
            stepNumber: 3,
            pieceId: piece.id,
            title: 'Mark Shoulder Width',
            instruction:
                'From top corner (B), measure ${fmt(halfSh)} RIGHT to mark '
                'shoulder tip (C).',
            referenceAnchor: 'B',
            targetAnchor: 'C',
            dimensionMm: halfSh,
            highlightPath: ContourPath.fromPoints([neckTop, shTip]),
            highlightPoint: shTip,
            tip: shRed > 1.0
                ? 'Reduced by ${fmt(shRed)} for deep back neck to prevent shoulder slip.'
                : 'Full shoulder retained for boat / close neck support.',
          ),
          MarkingStep(
            stepNumber: 4,
            pieceId: piece.id,
            title: 'Drop Armhole Depth & Chest Line',
            instruction:
                'Drop ${fmt(armH)} straight DOWN from shoulder line to draw '
                'horizontal chest line to (D). Total width with side seam is '
                '${fmt(box.width)}.',
            referenceAnchor: 'C',
            targetAnchor: 'D',
            dimensionMm: armH,
            highlightPath: ContourPath.fromPoints([
              Vec2(box.minX, underarm.y),
              Vec2(box.maxX, underarm.y),
            ]),
            highlightPoint: underarm,
            tip:
                'Draw 2–3 parallel let-out stitch lines inside the side seam margin!',
          ),
          MarkingStep(
            stepNumber: 5,
            pieceId: piece.id,
            title: 'Trace Back Neck & Armhole Curves',
            instruction:
                'Sweep back neckline smoothly (keep first 0.5" horizontal at '
                'fold so unfolding forms no beak). Blend armhole with a French '
                'curve and snip 2 notches for BACK.',
            highlightPath: piece.cutContour,
            tip:
                'Staystitch curved neck & armhole edges immediately after cutting.',
          ),
          if (piece.darts.isNotEmpty)
            MarkingStep(
              stepNumber: 6,
              pieceId: piece.id,
              title: 'Mark Back Waist Dart',
              instruction:
                  'Mark the vertical back dart centered under the shoulder '
                  'blade (${fmt(piece.darts.first.intakeMm)} wide total).',
              highlightPoint: piece.darts.first.apex,
              tip: 'End dart smoothly without backstitching at the point.',
            ),
        ]);

      case 'front':
        final apex = piece.anchors['apex']?.position ?? box.center;
        final isBias = piece.grainType == GrainType.crossBias45;

        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: isBias
                ? 'Align Front on 45° Cross Bias (Ureb)'
                : 'Align Front on Straight Grain',
            instruction: isBias
                ? 'Place grainline arrow parallel to the 45° diagonal bias for '
                      'soft silk stretch and mold-to-body bust fit.'
                : 'Keep center-front edge strictly parallel to the selvage '
                      '(0° grain) for crisp daily-wear structure.',
            highlightPath: piece.grainline == null
                ? null
                : ContourPath.fromPoints([
                    piece.grainline!.start,
                    piece.grainline!.end,
                  ]),
            tip: isBias
                ? 'Staystitch curves immediately so bias edges do not stretch!'
                : 'Straight cut uses less cloth (~0.85 m–1.0 m).',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Outline Front Frame & Scooped Armhole',
            instruction:
                'Mark bounding box ${fmt(box.width)} wide × ${fmt(box.height)} '
                'high. Scoop front armhole ~0.5" deeper than back to avoid '
                'armpit bunching. Snip 1 notch for FRONT.',
            highlightPath: piece.cutContour,
          ),
          MarkingStep(
            stepNumber: 3,
            pieceId: piece.id,
            title: 'Punch Bust Apex Dot',
            instruction:
                'Locate bust apex drill dot (${fmt(apex.x - box.minX)} right '
                'from left edge, ${fmt(box.maxY - apex.y)} down from shoulder '
                'top). Mark gently with chalk or dressmaker carbon.',
            highlightPoint: apex,
            tip:
                'Always double-check apex height while wearing the exact saree bra.',
          ),
          MarkingStep(
            stepNumber: 4,
            pieceId: piece.id,
            title: 'Mark All ${piece.darts.length} Front Darts',
            instruction: piece.darts.length >= 4
                ? 'Draw Main Lower dart, Armhole dart, Hook-Side dart, and Side-Seam dart all aimed toward the apex dot — stop stitch lines 0.75"–1.25" short of the apex for a smooth rounded bust.'
                : 'Draw Main Lower dart, Armhole dart, and Hook-Side dart all aimed toward the apex dot — stop stitch lines 0.75"–1.25" short of the apex for a smooth rounded bust.',
            highlightPoint: piece.darts.isNotEmpty
                ? piece.darts.first.stitchStopPoint
                : apex,
            tip:
                'Leave thread tails at dart tips and tie by hand — never backstitch!',
          ),
        ]);

      case 'cross_patti':
        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Mark Cross Patti Rectangle',
            instruction:
                'Cut 2 main + 2 lining pieces measuring '
                '${fmt(box.height)} long × ${fmt(box.width)} wide at hook side.',
            dimensionMm: box.height,
            highlightPath: piece.cutContour,
            tip:
                'Double-layering with cotton asthar gives firm lower-bust support.',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Shape Contoured Upper Seam',
            instruction:
                'Trace the curved top edge carefully so it matches the closed '
                'lower front dart curve end-to-end.',
            highlightPoint: box.center,
          ),
        ]);

      case 'sleeve':
        final capArc = m['sleeveCapArc'] ?? 0.0;
        final armArc = m['totalArmholeArc'] ?? 0.0;
        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Fold Cloth & Align Border',
            instruction:
                'Fold remaining cloth into 4 layers (mirror pair). Place any '
                'decorative saree border straight along the bottom hem edge.',
            highlightPath: ContourPath.fromPoints([bl, br]),
            tip: 'Verify one-way motifs face upward on BOTH sleeves!',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Mark Sleeve Length & Hem Width',
            instruction:
                'Mark total height ${fmt(box.height)} (length + hem/cap margins) '
                'and total bicep width ${fmt(box.width)}.',
            dimensionMm: box.height,
            highlightPath: piece.cutContour,
          ),
          MarkingStep(
            stepNumber: 3,
            pieceId: piece.id,
            title: 'Shape Asymmetric Cap & Snip Notches',
            instruction:
                'Draw sleeve crown curve (${fmt(capArc)} vs armhole '
                '${fmt(armArc)}). Cut 1 notch on FRONT scoop, 2 notches on BACK '
                'curve, and 1 center tick at shoulder peak.',
            highlightPoint: piece.anchors['crown']?.position,
            tip:
                'Attach sleeve using the Flat Method: pin crown notch to '
                'shoulder seam, then stitch outward left and right!',
          ),
        ]);

      case 'princess_center':
      case 'sabya_center':
        final apex = piece.anchors['apex']?.position ?? box.center;
        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Transfer ${piece.name} Outline',
            instruction:
                'Place center edge ${piece.isCutOnFold ? "strictly on FOLD" : "with hook allowance"}. '
                'Mark perimeter ${fmt(box.width)} × ${fmt(box.height)}.',
            highlightPath: piece.cutContour,
            tip:
                'Keep the princess curve smooth — press seam flat over a tailor ham.',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Snip Double Apex Alignment Notch',
            instruction:
                'Punch bust apex dot and cut a small double notch on the outer '
                'curved princess seam so it locks cleanly with the side panel.',
            highlightPoint: apex,
            tip: 'Staystitch the curved neckline immediately after cutting.',
          ),
        ]);

      case 'princess_side':
      case 'sabya_side':
        final apex = piece.anchors['apex']?.position ?? box.center;
        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Transfer ${piece.name} (Mirror Pair)',
            instruction:
                'Cut 2 mirrored pieces (${fmt(box.width)} × ${fmt(box.height)}) '
                'with side-seam alteration reserve included.',
            highlightPath: piece.cutContour,
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Pin Double Apex Notches Together',
            instruction:
                'Match double apex notch on this curved edge to the Center panel, '
                'then pin outward toward armhole and waist without stretching.',
            highlightPoint: apex,
            tip:
                'Clip tiny V-reliefs along the curved seam allowance (stop 2mm from stitch).',
          ),
        ]);

      case 'katori_cup':
        final apex = piece.anchors['apex']?.position ?? box.center;
        steps.addAll([
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Cut Katori Cup on 45° Cross Bias',
            instruction:
                'Align grain arrow strictly along the 45° diagonal bias (ureb) '
                'and cut 2 mirrored cup pieces (${fmt(box.width)} × ${fmt(box.height)}).',
            highlightPath: piece.cutContour,
            tip:
                '45° bias gives the Katori blouse its signature smooth rounded cup lift!',
          ),
          MarkingStep(
            stepNumber: 2,
            pieceId: piece.id,
            title: 'Mark Bottom Cup Dart & Apex Dot',
            instruction:
                'Draw the central V-dart pointing upward to the bust apex dot. '
                'Stop stitch line 0.75" below apex and tie thread tails by hand.',
            highlightPoint: apex,
          ),
        ]);

      case 'katori_side':
        steps.add(
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Cut Katori Side Cradle (Pair)',
            instruction:
                'Cut 2 mirrored side cradle panels (${fmt(box.width)} × ${fmt(box.height)}) '
                'on straight grain. Snip 1 notch on the front armhole scoop.',
            highlightPath: piece.cutContour,
            tip:
                'Match curved inner edge to Katori Cup carefully without pulling the bias edge.',
          ),
        );

      case 'sabya_belt':
        steps.add(
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Cut Broad Midriff Yoke Belt',
            instruction:
                'Cut 2 main + 2 lining pieces (${fmt(box.width)} × ${fmt(box.height)}). '
                'Fuse light cotton canvas interlining for firm bridal support.',
            highlightPath: piece.cutContour,
            tip:
                'Top-stitch the lower edge from inside before joining side seams.',
          ),
        );

      case 'bias_strip':
        steps.add(
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Cut 45° Bias Piping / Facing Strip',
            instruction:
                'Cut strip ${fmt(box.width)} long × ${fmt(box.height)} wide strictly '
                'along 45° diagonal bias so it hugs curved necklines without rippling.',
            highlightPath: piece.cutContour,
            tip:
                'Join short ends at a 45° miter angle to eliminate bulk inside piping.',
          ),
        );

      default:
        steps.add(
          MarkingStep(
            stepNumber: 1,
            pieceId: piece.id,
            title: 'Mark ${piece.name}',
            instruction:
                'Transfer closed perimeter (${fmt(box.width)} × ${fmt(box.height)}) '
                '— ${piece.cutInstruction}.',
            highlightPath: piece.cutContour,
          ),
        );
    }
  }

  return steps;
}

/// Easy-stitching assembly sequence surfaced as a quick reference sheet inside
/// the Marking Guide (from `TAILORING_RESEARCH_KNOWLEDGE_BASE.md`).
const List<({String title, String detail})> kEasyStitchingChecklist = [
  (
    title: '1. Staystitch curves',
    detail:
        'Run a straight basting stitch 1/8" inside curved necks & armholes immediately after cutting.',
  ),
  (
    title: '2. Attach cotton lining (asthar)',
    detail:
        'Stitch main fabric + lining along neck & hem, snip tight curve reliefs (stop 2mm from seam), turn & press flat.',
  ),
  (
    title: '3. Stitch front darts',
    detail:
        'Sew wide edge → tip. Stop short of apex, leave thread tails, and tie by hand (no backstitch!).',
  ),
  (
    title: '4. Attach Cross Patti / Yoke',
    detail: 'Enclose raw lower dart edges cleanly inside the doubled belt.',
  ),
  (
    title: '5. Join shoulders',
    detail: 'Right sides together — double-stitch shoulders for strength.',
  ),
  (
    title: '6. Finish neck piping / bias facing',
    detail:
        'Use 1.25"–1.5" strips cut at 45° bias for smooth ripple-free curves.',
  ),
  (
    title: '7. Attach sleeves (Flat Method)',
    detail:
        'Match crown tick to shoulder seam & single FRONT notch to front scoop; stitch left then right.',
  ),
  (
    title: '8. Side seams w/ alteration reserve',
    detail:
        'Sew main fit line, then add 2–3 parallel let-out stitches spaced 0.25" apart inside the 1.5"–2" margin!',
  ),
  (
    title: '9. Hook & Eye patti + hem',
    detail: 'Finish double-fold placket overlap so hooks never gap open.',
  ),
];

/// Returns all marking steps belonging to a specific [pieceId].
List<MarkingStep> markingStepsForPiece(List<MarkingStep> all, String pieceId) =>
    all.where((s) => s.pieceId == pieceId).toList();
