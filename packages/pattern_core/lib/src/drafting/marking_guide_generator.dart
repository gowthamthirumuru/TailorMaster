import '../ir/marking_step.dart';
import '../ir/pattern_document.dart';
import '../marking/marking_engine.dart';
import '../marking/marking_models.dart';
import '../math/units.dart';

/// Generates ordered chalk-marking instructions directly from a drafted
/// [PatternDocument] via the dedicated [MarkingEngine].
List<MarkingStep> generateMarkingSteps(
  PatternDocument doc, {
  DisplayUnit unit = DisplayUnit.inches,
  MarkingPrecision precision = MarkingPrecision.standard,
}) => const MarkingEngine()
    .generate(doc, unit: unit, precision: precision)
    .allSteps;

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
