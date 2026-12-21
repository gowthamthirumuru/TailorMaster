import '../ir/pattern_document.dart';
import '../math/units.dart';
import 'marking_models.dart';
import 'piece_marking_builders.dart';

/// Dedicated pure-Dart **Blueprint Marking Engine** converting any drafted
/// [PatternDocument] into a crystal-clear, progressive, tape-measure-ready
/// [MarkingGuidePlan] (zero Flutter imports, 100% geometry-derived).
class MarkingEngine {
  const MarkingEngine();

  static const String currentVersion = '2.0.0';

  /// Generates ordered chalk-marking plans using the optimal `18–24` step
  /// grouped-by-corner flow with exact ruler-offset curve plot dots and true
  /// `45°` corner diagonals.
  MarkingGuidePlan generate(
    PatternDocument document, {
    DisplayUnit unit = DisplayUnit.inches,
    bool useFractions = false,
    MarkingPrecision precision = MarkingPrecision.standard,
  }) {
    final piecePlans = <PieceMarkingPlan>[
      for (final piece in document.pieces)
        buildPieceMarkingPlan(
          document: document,
          piece: piece,
          unit: unit,
          useFractions: useFractions,
          precision: precision,
        ),
    ];

    return MarkingGuidePlan(
      documentId: document.id,
      unit: unit,
      precision: precision,
      version: currentVersion,
      pieces: List.unmodifiable(piecePlans),
    );
  }
}
