import '../ir/pattern_document.dart';
import '../ir/pattern_piece.dart';
import '../math/polygon_ops.dart';
import 'diagnostics.dart';

/// Validates mathematical integrity of a generated [PatternDocument] before
/// rendering, printing, projecting, or exporting to plotters/lasers.
List<PatternDiagnostic> validatePatternDocument(
  PatternDocument doc, {
  double closureToleranceMm = 0.2,
  double minAreaMm2 = 100.0,
}) {
  final out = <PatternDiagnostic>[];

  if (doc.pieces.isEmpty) {
    out.add(
      const PatternDiagnostic(
        code: 'EMPTY_PATTERN',
        severity: DiagnosticSeverity.error,
        message: 'Pattern document contains no cuttable pieces.',
      ),
    );
    return out;
  }

  for (final piece in doc.pieces) {
    out.addAll(
      validatePatternPiece(
        piece,
        closureToleranceMm: closureToleranceMm,
        minAreaMm2: minAreaMm2,
      ),
    );
  }
  return out;
}

/// Validates a single [PatternPiece] for closed, non-degenerate, simple paths.
List<PatternDiagnostic> validatePatternPiece(
  PatternPiece piece, {
  double closureToleranceMm = 0.2,
  double minAreaMm2 = 100.0,
}) {
  final out = <PatternDiagnostic>[];

  if (!piece.cutContour.isFinite) {
    out.add(
      PatternDiagnostic(
        code: 'NON_FINITE_COORDS',
        severity: DiagnosticSeverity.error,
        field: piece.id,
        message: 'Piece "${piece.name}" contains NaN or Infinity coordinates.',
      ),
    );
    return out;
  }

  if (!piece.cutContour.isGeometricallyClosed(
    toleranceMm: closureToleranceMm,
  )) {
    final gap = piece.cutContour.isEmpty
        ? double.infinity
        : piece.cutContour.start.distanceTo(piece.cutContour.end);
    out.add(
      PatternDiagnostic(
        code: 'OPEN_CUT_CONTOUR',
        severity: DiagnosticSeverity.error,
        field: piece.id,
        message:
            'Piece "${piece.name}" cut contour is not closed (gap: ${gap.toStringAsFixed(2)} mm).',
      ),
    );
  }

  final flat = piece.cutContour.flatten(maxErrorMm: 0.25);
  final area = signedArea(flat).abs();
  if (area < minAreaMm2) {
    out.add(
      PatternDiagnostic(
        code: 'DEGENERATE_AREA',
        severity: DiagnosticSeverity.error,
        field: piece.id,
        message:
            'Piece "${piece.name}" area (${area.toStringAsFixed(1)} mm²) is too small.',
      ),
    );
  }

  final selfHit = findFirstSelfIntersection(flat);
  if (selfHit != null) {
    out.add(
      PatternDiagnostic(
        code: 'SELF_INTERSECTING_CUT',
        severity: DiagnosticSeverity.error,
        field: piece.id,
        message:
            'Piece "${piece.name}" cut contour crosses itself at $selfHit.',
      ),
    );
  }

  if (piece.cutContour.hasInternalGaps(toleranceMm: closureToleranceMm)) {
    out.add(
      PatternDiagnostic(
        code: 'DISCONNECTED_CUT_CONTOUR',
        severity: DiagnosticSeverity.error,
        field: piece.id,
        message:
            'Piece "${piece.name}" cut contour has an internal gap of '
            '${piece.cutContour.maxInternalGapMm().toStringAsFixed(2)} mm.',
      ),
    );
  }

  if (piece.stitchContour != null) {
    final stitch = piece.stitchContour!;
    if (!stitch.isFinite) {
      out.add(
        PatternDiagnostic(
          code: 'NON_FINITE_STITCH',
          severity: DiagnosticSeverity.error,
          field: '${piece.id}.stitch',
          message:
              'Piece "${piece.name}" stitch contour contains non-finite coordinates.',
        ),
      );
    } else if (!stitch.isGeometricallyClosed(toleranceMm: closureToleranceMm)) {
      out.add(
        PatternDiagnostic(
          code: 'OPEN_STITCH_CONTOUR',
          severity: DiagnosticSeverity.warning,
          field: '${piece.id}.stitch',
          message:
              'Piece "${piece.name}" stitch contour is not cleanly closed.',
        ),
      );
    } else {
      final sHit = findFirstSelfIntersection(stitch.flatten(maxErrorMm: 0.25));
      if (sHit != null) {
        out.add(
          PatternDiagnostic(
            code: 'SELF_INTERSECTING_STITCH',
            severity: DiagnosticSeverity.warning,
            field: '${piece.id}.stitch',
            message:
                'Piece "${piece.name}" stitch contour crosses itself at $sHit.',
          ),
        );
      }
    }
  }

  // Validate finiteness of piece annotations (notches, grain, drill holes, darts).
  var invalidAnnotation = false;
  for (final n in piece.notches) {
    if (!n.position.isFinite || !n.inwardNormal.isFinite) {
      invalidAnnotation = true;
    }
  }
  if (piece.grainline != null &&
      (!piece.grainline!.start.isFinite || !piece.grainline!.end.isFinite)) {
    invalidAnnotation = true;
  }
  for (final h in piece.drillHoles) {
    if (!h.isFinite) invalidAnnotation = true;
  }
  for (final d in piece.darts) {
    if (!d.legStart.isFinite || !d.legEnd.isFinite || !d.apex.isFinite) {
      invalidAnnotation = true;
    }
  }
  for (final l in piece.internalLines) {
    if (!l.isFinite) invalidAnnotation = true;
  }
  if (invalidAnnotation) {
    out.add(
      PatternDiagnostic(
        code: 'NON_FINITE_ANNOTATION',
        severity: DiagnosticSeverity.error,
        field: '${piece.id}.annotations',
        message:
            'Piece "${piece.name}" contains non-finite annotation coordinates.',
      ),
    );
  }

  final outerBox = piece.boundingBox();
  for (var i = 0; i < piece.internalCutouts.length; i++) {
    final hole = piece.internalCutouts[i];
    if (!hole.isFinite ||
        !hole.isGeometricallyClosed(toleranceMm: closureToleranceMm)) {
      out.add(
        PatternDiagnostic(
          code: 'OPEN_INTERNAL_CUTOUT',
          severity: DiagnosticSeverity.error,
          field: '${piece.id}.cutout[$i]',
          message: 'Internal cutout #$i on "${piece.name}" is open or invalid.',
        ),
      );
    } else if (!outerBox.containsPoint(hole.boundingBox().center)) {
      out.add(
        PatternDiagnostic(
          code: 'CUTOUT_OUTSIDE_PIECE',
          severity: DiagnosticSeverity.warning,
          field: '${piece.id}.cutout[$i]',
          message:
              'Internal cutout #$i on "${piece.name}" falls outside piece bounds.',
        ),
      );
    }
  }

  return out;
}

/// Checks whether two joining seams (e.g. princess panel seams, cross patti,
/// or sleeve cap vs armhole) match within `[minEaseMm, maxEaseMm]`.
PatternDiagnostic? checkSeamMatch({
  required String pairName,
  required double lengthAMm,
  required double lengthBMm,
  double minEaseMm = -1.5,
  double maxEaseMm = 1.5,
}) {
  final diff = lengthBMm - lengthAMm;
  if (diff < minEaseMm || diff > maxEaseMm) {
    return PatternDiagnostic(
      code: 'SEAM_LENGTH_MISMATCH',
      severity: DiagnosticSeverity.warning,
      field: pairName,
      message:
          '$pairName difference is ${diff.toStringAsFixed(1)} mm '
          '(expected ${minEaseMm.toStringAsFixed(1)} to ${maxEaseMm.toStringAsFixed(1)} mm).',
    );
  }
  return null;
}
