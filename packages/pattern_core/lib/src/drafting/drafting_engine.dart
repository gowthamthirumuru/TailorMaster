import '../ir/pattern_document.dart';
import 'blouse/blouse_inputs.dart';
import 'blouse/three_dart_blouse.dart';

/// Central entry point dispatching garment drafting requests into pure
/// parametric generators.
///
/// Phase 3 supports [BlouseFamily.threeDart] (`FO`/`BO` × `WP`/`WOP`, all 6
/// base sleeves & 8 neck shapes). Phase 9 plugs in `4-Dart`, `Princess`,
/// `Katori`, and `Sabyasachi` without changing callers.
class DraftingEngine {
  const DraftingEngine();

  PatternDocument draftBlouse(BlouseDraftRequest request) {
    return switch (request.family) {
      BlouseFamily.threeDart => draftThreeDartBlouse(request),
      _ => throw UnimplementedError(
        '${request.family.name} blouse drafting is scheduled for Phase 9.',
      ),
    };
  }
}
