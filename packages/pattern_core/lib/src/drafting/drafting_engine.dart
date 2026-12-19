import '../ir/pattern_document.dart';
import 'blouse/blouse_inputs.dart';
import 'blouse/four_dart_blouse.dart';
import 'blouse/katori_blouse.dart';
import 'blouse/princess_blouse.dart';
import 'blouse/sabyasachi_blouse.dart';
import 'blouse/three_dart_blouse.dart';

/// Central entry point dispatching garment drafting requests into pure
/// parametric generators across all 5 blouse families (`3-Dart`, `4-Dart`,
/// `Princess Cut`, `Katori`, `Sabyasachi`).
class DraftingEngine {
  const DraftingEngine();

  PatternDocument draftBlouse(BlouseDraftRequest request) {
    return switch (request.family) {
      BlouseFamily.threeDart => draftThreeDartBlouse(request),
      BlouseFamily.fourDart => draftFourDartBlouse(request),
      BlouseFamily.princess => draftPrincessBlouse(request),
      BlouseFamily.katori => draftKatoriBlouse(request),
      BlouseFamily.sabyasachi => draftSabyasachiBlouse(request),
    };
  }
}
