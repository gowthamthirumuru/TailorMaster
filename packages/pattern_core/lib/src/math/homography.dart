import 'dart:math' as math;

import 'package:meta/meta.dart';

import 'vec2.dart';

/// 3×3 projective homography matrix for 4-corner projector keystone calibration.
///
/// Maps logical pattern coordinates `(x, y)` in millimeters directly to
/// physical projected display coordinates `(u, v)` so every line renders at
/// true 1:1 scale even when the overhead projector is tilted.
@immutable
class Homography3x3 {
  Homography3x3(List<double> values) : values = _validatedCopy(values);

  const Homography3x3._raw(this.values);

  static List<double> _validatedCopy(List<double> input) {
    if (input.length != 9) {
      throw ArgumentError(
        'Homography3x3 requires exactly 9 values, got ${input.length}.',
      );
    }
    for (final v in input) {
      if (!v.isFinite) {
        throw ArgumentError('Homography3x3 values must all be finite.');
      }
    }
    return List<double>.unmodifiable(input);
  }

  /// Row-major 9 elements: `[h00, h01, h02, h10, h11, h12, h20, h21, h22]`.
  final List<double> values;

  static const Homography3x3 identity = Homography3x3._raw([
    1,
    0,
    0,
    0,
    1,
    0,
    0,
    0,
    1,
  ]);

  /// Computes a Hartley isotropic normalization matrix `T` mapping [pts] so
  /// their centroid is at `(0, 0)` and their average distance from origin is
  /// `sqrt(2)`.
  static ({List<double> t, List<double> tInv, List<Vec2> norm})
  _hartleyNormalize(List<Vec2> pts) {
    var cx = 0.0;
    var cy = 0.0;
    for (final p in pts) {
      cx += p.x;
      cy += p.y;
    }
    cx /= pts.length;
    cy /= pts.length;

    var avgDist = 0.0;
    for (final p in pts) {
      avgDist += math.sqrt((p.x - cx) * (p.x - cx) + (p.y - cy) * (p.y - cy));
    }
    avgDist /= pts.length;
    if (avgDist < 1e-9 || !avgDist.isFinite) {
      throw ArgumentError('Calibration quad points are coincident/degenerate.');
    }

    final scale = math.sqrt2 / avgDist;
    final norm = pts
        .map((p) => Vec2((p.x - cx) * scale, (p.y - cy) * scale))
        .toList(growable: false);

    // T = [[s, 0, -s*cx], [0, s, -s*cy], [0, 0, 1]]
    final t = <double>[scale, 0, -scale * cx, 0, scale, -scale * cy, 0, 0, 1];
    final invS = 1.0 / scale;
    final tInv = <double>[invS, 0, cx, 0, invS, cy, 0, 0, 1];
    return (t: t, tInv: tInv, norm: norm);
  }

  static List<double> _mul3x3(List<double> a, List<double> b) {
    final out = List<double>.filled(9, 0.0);
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        out[r * 3 + c] =
            a[r * 3 + 0] * b[0 * 3 + c] +
            a[r * 3 + 1] * b[1 * 3 + c] +
            a[r * 3 + 2] * b[2 * 3 + c];
      }
    }
    return out;
  }

  /// Solves the 4-point normalized Direct Linear Transform (DLT) mapping
  /// [src] → [dst].
  ///
  /// Both lists must contain exactly 4 finite non-collinear points in matching
  /// order (e.g. TL, TR, BR, BL). Throws [ArgumentError] on singular quads.
  factory Homography3x3.fromFourPoints(List<Vec2> src, List<Vec2> dst) {
    if (src.length != 4 || dst.length != 4) {
      throw ArgumentError(
        'Homography requires exactly 4 source and 4 destination points.',
      );
    }
    for (var i = 0; i < 4; i++) {
      if (!src[i].isFinite || !dst[i].isFinite) {
        throw ArgumentError('Homography points must be finite.');
      }
    }

    final nSrc = _hartleyNormalize(src);
    final nDst = _hartleyNormalize(dst);

    // Solve 8x8 linear system in Hartley-normalized coordinates (h22 = 1).
    // Uses homogeneous fallback if a quad forces h22 == 0 in normalized frame.
    final a = List.generate(8, (_) => List<double>.filled(9, 0.0));
    for (var i = 0; i < 4; i++) {
      final sx = nSrc.norm[i].x;
      final sy = nSrc.norm[i].y;
      final dx = nDst.norm[i].x;
      final dy = nDst.norm[i].y;

      final r0 = i * 2;
      a[r0][0] = sx;
      a[r0][1] = sy;
      a[r0][2] = 1.0;
      a[r0][6] = -dx * sx;
      a[r0][7] = -dx * sy;
      a[r0][8] = dx;

      final r1 = r0 + 1;
      a[r1][3] = sx;
      a[r1][4] = sy;
      a[r1][5] = 1.0;
      a[r1][6] = -dy * sx;
      a[r1][7] = -dy * sy;
      a[r1][8] = dy;
    }

    // Gaussian elimination with partial pivoting (scaled tolerance).
    var maxEntry = 0.0;
    for (final row in a) {
      for (final v in row) {
        if (v.abs() > maxEntry) maxEntry = v.abs();
      }
    }
    final pivotTol = math.max(1e-12, maxEntry * 1e-10);

    for (var col = 0; col < 8; col++) {
      var pivotRow = col;
      var maxAbs = a[col][col].abs();
      for (var row = col + 1; row < 8; row++) {
        final v = a[row][col].abs();
        if (v > maxAbs) {
          maxAbs = v;
          pivotRow = row;
        }
      }
      if (maxAbs < pivotTol) {
        throw ArgumentError(
          'Calibration quad is degenerate (collinear points).',
        );
      }
      if (pivotRow != col) {
        final tmp = a[col];
        a[col] = a[pivotRow];
        a[pivotRow] = tmp;
      }

      final pivot = a[col][col];
      for (var j = col; j <= 8; j++) {
        a[col][j] /= pivot;
      }
      for (var row = 0; row < 8; row++) {
        if (row == col) continue;
        final factor = a[row][col];
        for (var j = col; j <= 8; j++) {
          a[row][j] -= factor * a[col][j];
        }
      }
    }

    final hNorm = <double>[
      a[0][8],
      a[1][8],
      a[2][8],
      a[3][8],
      a[4][8],
      a[5][8],
      a[6][8],
      a[7][8],
      1.0,
    ];

    // Un-normalize: H = T_dst^-1 * H_norm * T_src
    final h = _mul3x3(_mul3x3(nDst.tInv, hNorm), nSrc.t);

    // Scale stably: prefer h22 == 1 when safe, otherwise normalize by maxAbs.
    var maxH = 0.0;
    for (final v in h) {
      if (v.abs() > maxH) maxH = v.abs();
    }
    if (maxH < 1e-12 || !maxH.isFinite) {
      throw ArgumentError('Calibration quad produced a degenerate homography.');
    }
    final norm = h[8].abs() > maxH * 1e-6 ? h[8] : maxH;
    final scaled = h.map((v) => v / norm).toList(growable: false);
    return Homography3x3(scaled);
  }

  /// Transforms point [p] through this projective homography.
  Vec2 transform(Vec2 p) {
    final w = values[6] * p.x + values[7] * p.y + values[8];
    final scale = math.max(
      1.0,
      values[6].abs() * p.x.abs() +
          values[7].abs() * p.y.abs() +
          values[8].abs(),
    );
    if (w.abs() < scale * 1e-10) {
      throw StateError('Homography projection divided by zero at $p.');
    }
    final x = (values[0] * p.x + values[1] * p.y + values[2]) / w;
    final y = (values[3] * p.x + values[4] * p.y + values[5]) / w;
    return Vec2(x, y);
  }

  /// Returns the inverse homography (`dst -> src`).
  Homography3x3 inverse() {
    final m = values;
    final c00 = m[4] * m[8] - m[5] * m[7];
    final c01 = -(m[3] * m[8] - m[5] * m[6]);
    final c02 = m[3] * m[7] - m[4] * m[6];
    final c10 = -(m[1] * m[8] - m[2] * m[7]);
    final c11 = m[0] * m[8] - m[2] * m[6];
    final c12 = -(m[0] * m[7] - m[1] * m[6]);
    final c20 = m[1] * m[5] - m[2] * m[4];
    final c21 = -(m[0] * m[5] - m[2] * m[3]);
    final c22 = m[0] * m[4] - m[1] * m[3];

    final cofactors = [c00, c10, c20, c01, c11, c21, c02, c12, c22];
    var maxAbs = 0.0;
    for (final c in cofactors) {
      if (c.abs() > maxAbs) maxAbs = c.abs();
    }
    var matScale = 0.0;
    for (final v in m) {
      if (v.abs() > matScale) matScale = v.abs();
    }
    final det = m[0] * c00 + m[1] * c01 + m[2] * c02;
    final detTol = math.max(1e-18, matScale * matScale * matScale * 1e-11);
    if (det.abs() < detTol || maxAbs < 1e-18) {
      throw StateError('Homography matrix is singular and cannot be inverted.');
    }

    // Never divide by a tiny c22; normalize by c22 only when well-scaled.
    final norm = c22.abs() > maxAbs * 1e-6 ? c22 : maxAbs;
    return Homography3x3(
      cofactors.map((v) => v / norm).toList(growable: false),
    );
  }

  /// Exports column-major 16-element array compatible with Flutter `Matrix4.fromList`.
  List<double> toColumnMajor4x4() => [
    values[0],
    values[3],
    0.0,
    values[6],
    values[1],
    values[4],
    0.0,
    values[7],
    0.0,
    0.0,
    1.0,
    0.0,
    values[2],
    values[5],
    0.0,
    values[8],
  ];
}
