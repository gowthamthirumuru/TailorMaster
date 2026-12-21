import 'dart:math' as math;

import 'package:meta/meta.dart';

import '../ir/annotations.dart';
import '../ir/pattern_document.dart';
import '../math/units.dart';
import 'diagnostics.dart';

/// Actionable, plain-English **Pre-Cut Tailor Safety Check** emitted before a
/// tailor takes shears to expensive silk or bridal fabric.
@immutable
class PreCutCheckItem {
  const PreCutCheckItem({
    required this.code,
    required this.title,
    required this.message,
    required this.fixHint,
    required this.severity,
  });

  final String code;
  final String title;
  final String message;
  final String fixHint;
  final DiagnosticSeverity severity;

  bool get isBlocking => severity == DiagnosticSeverity.error;
  bool get isWarning => severity == DiagnosticSeverity.warning;
}

/// Runs real-world tailoring safety checks across a drafted [PatternDocument].
List<PreCutCheckItem> runPreCutSanityChecks(PatternDocument doc) {
  final checks = <PreCutCheckItem>[];
  final m = doc.computedMetricsMm;
  final family = doc.metadata['family'] ?? '';
  final opening = doc.metadata['opening'] ?? '';
  final back = doc.pieceById('back');
  final front =
      doc.pieceById('front') ??
      doc.pieceById('princess_center') ??
      doc.pieceById('shoulder_princess_center') ??
      doc.pieceById('sabya_center');

  // 1. Armhole ↔ Sleeve Cap Ease Check
  final armhole = m['totalArmholeArc'];
  final cap = m['sleeveCapArc'];
  final ease = m['sleeveCapEase'];
  if (armhole != null && cap != null && ease != null && ease != 0) {
    if (ease < -3.0) {
      checks.add(
        PreCutCheckItem(
          code: 'SLEEVE_CAP_TOO_SMALL',
          title: 'Sleeve Cap Tighter Than Armhole',
          message:
              'Sleeve cap is ${mmToInch(ease.abs()).toStringAsFixed(2)}" smaller than the bodice armhole — stitching will pull and pucker.',
          fixHint:
              'Increase sleeve cap ease slightly or double-check Bicep / Armhole round.',
          severity: DiagnosticSeverity.error,
        ),
      );
    } else if (ease > 38.0) {
      checks.add(
        PreCutCheckItem(
          code: 'SLEEVE_CAP_HIGH_EASE',
          title: 'High Sleeve Cap Ease (Gather Needed)',
          message:
              'Sleeve cap has +${mmToInch(ease).toStringAsFixed(2)}" extra arc — intended for puff/gathered styles.',
          fixHint: 'Run 2 basting rows across the crown to ease/gather evenly.',
          severity: DiagnosticSeverity.info,
        ),
      );
    }
  }

  // 2. Shoulder-Slip Risk on Deep Back without Dori
  final backNeckDepth = m['effectiveBackNeckDepth'] ?? 0.0;
  final backDrop = doc.metadata['backDropStyle'] ?? '';
  if (backNeckDepth > inchToMm(8.25) && back != null) {
    final hasTieNote =
        family == 'tieBackCholi' ||
        backDrop.toLowerCase().contains('dori') ||
        backDrop.toLowerCase().contains('tie');
    if (!hasTieNote) {
      checks.add(
        PreCutCheckItem(
          code: 'BACK_DEEP_NO_DORI',
          title: 'Deep Back Shoulder-Slip Check',
          message:
              'Back neck drops ${mmToInch(backNeckDepth).toStringAsFixed(1)}" deep — wide shoulders may slide off during wear.',
          fixHint:
              'Add matching dori / tie-back strings 2½"–3" down from the shoulder seam.',
          severity: DiagnosticSeverity.warning,
        ),
      );
    }
  }

  // 3. Head-Entry Check on Unopened Folded Back + Collar / Close Neck
  final hasCollar = doc.pieces.any((p) => p.id.startsWith('collar_'));
  final isClosedBack =
      back != null && back.isCutOnFold && opening != 'BO' && opening != 'FO';
  if (isClosedBack && hasCollar) {
    checks.add(
      PreCutCheckItem(
        code: 'CLOSE_NECK_FOLD_HEAD',
        title: 'Head-Entry Opening Needed',
        message:
            'Collared blouse has a folded back and no hook/zip opening — it may not slip over the head.',
        fixHint:
            'Add a concealed side/back zip or switch to Front/Back Hook Opening.',
        severity: DiagnosticSeverity.warning,
      ),
    );
  }

  // 4. Narrow Cutout Bridge Check (ASTMs L11 internal windows)
  for (final piece in doc.pieces) {
    if (piece.internalCutouts.isEmpty) continue;
    final pBox = piece.boundingBox();
    for (final c in piece.internalCutouts) {
      final cBox = c.boundingBox();
      final minMargin = math.min(
        math.min(cBox.minX - pBox.minX, pBox.maxX - cBox.maxX),
        math.min(cBox.minY - pBox.minY, pBox.maxY - cBox.maxY),
      );
      if (minMargin < inchToMm(0.75)) {
        checks.add(
          PreCutCheckItem(
            code: 'NARROW_CUTOUT_BRIDGE',
            title: 'Narrow Bridge Around ${piece.name} Cutout',
            message:
                'Only ${mmToInch(math.max(0, minMargin)).toStringAsFixed(2)}" of fabric remains beside cutout "${c.id ?? 'window'}".',
            fixHint:
                'Fuse firm paper canvas / buckram underneath so the narrow edge never tears.',
            severity: DiagnosticSeverity.warning,
          ),
        );
        break;
      }
    }
  }

  // 5. Cross-Bias Plunge Stay-Tape Warning
  final isBiasFront =
      front != null && front.grainType == GrainType.crossBias45;
  final frontNeckDepth = m['effectiveFrontNeckDepth'] ?? 0.0;
  if (isBiasFront &&
      (frontNeckDepth > inchToMm(7.0) || backNeckDepth > inchToMm(7.5))) {
    checks.add(
      PreCutCheckItem(
        code: 'BIAS_PLUNGE_STAYTAPE',
        title: '45° Bias Plunge — Stay-Tape Required',
        message:
            'Deep neckline on bias-cut fabric will stretch during pressing and stitching.',
        fixHint:
            'Staystitch or apply ⅜" clear/cotton stay-tape right after cutting.',
        severity: DiagnosticSeverity.warning,
      ),
    );
  }

  // 6. Single-Layer / Asymmetric Unfolded Guard
  if (family == 'oneShoulderAsymmetric' || family == 'angrakhaWrap') {
    checks.add(
      PreCutCheckItem(
        code: 'SINGLE_LAYER_CUT_WARNING',
        title: 'Asymmetric Cut — Do NOT Fold Cloth',
        message:
            'This style is asymmetric — cutting on a double fold will make Left & Right sides identical by mistake.',
        fixHint:
            'Spread fabric flat in a SINGLE layer, right side UP, before chalking.',
        severity: DiagnosticSeverity.warning,
      ),
    );
  }

  // 7. Boning / Strapless Support Reminder
  if (family == 'corsetBustier' ||
      family == 'tubeStrapless' ||
      family == 'sculptedSweetheartBustier' ||
      family == 'splitBackCorsetCholi') {
    checks.add(
      PreCutCheckItem(
        code: 'STRAPLESS_BONING_NOTE',
        title: 'Structured Support Required',
        message:
            'Fitted bustier / corset relies on vertical boning to prevent rolling at the waist.',
        fixHint:
            'Insert rigilene or spiral steel boning inside channels; stop ½" short of seamlines.',
        severity: DiagnosticSeverity.info,
      ),
    );
  }

  // 8. Surface any core geometry errors cleanly
  for (final d in doc.diagnostics) {
    if (d.severity == DiagnosticSeverity.error) {
      checks.add(
        PreCutCheckItem(
          code: d.code,
          title: 'Geometry Check Failed',
          message: d.message,
          fixHint: 'Review measurements or neck/shoulder options before cutting.',
          severity: DiagnosticSeverity.error,
        ),
      );
    }
  }

  // Sort blocking errors first, then warnings, then info tips.
  checks.sort((a, b) => a.severity.index.compareTo(b.severity.index));
  return checks;
}
