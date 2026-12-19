import 'package:meta/meta.dart';

import 'vec2.dart';

/// 3×3 projective homography matrix (`h33 = 1`) for 4-corner projector
/// keystone calibration.
///
/// Maps logical pattern coordinates `(x, y)` in millimeters directly to
/// physical projected display coordinates `(u, v)` so every line renders at
/// true 1:1 scale even when the overhead projector is tilted.
@immutable
class Homography3x3 {
  Homography3x3(this.values) : assert(values.length == 9);

  const Homography3x3._raw(this.values);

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

  /// Solves the 4-point Direct Linear Transform (DLT) mapping [src] → [dst].
  ///
  /// Both lists must contain exactly 4 non-collinear points in matching order
  /// (e.g. TL, TR, BR, BL). Throws [ArgumentError] on singular/collinear quads.
  factory Homography3x3.fromFourPoints(List<Vec2> src, List<Vec2> dst) {
    if (src.length != 4 || dst.length != 4) {
      throw ArgumentError(
        'Homography requires exactly 4 source and 4 destination points.',
      );
    }

    // Build 8x8 linear system A * h = b where h = [h00..h21], h22 = 1.
    final a = List.generate(8, (_) => List<double>.filled(9, 0.0));
    for (var i = 0; i < 4; i++) {
      final sx = src[i].x;
      final sy = src[i].y;
      final dx = dst[i].x;
      final dy = dst[i].y;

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

    // Gaussian elimination with partial pivoting.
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
      if (maxAbs < 1e-12) {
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

    return Homography3x3([
      a[0][8],
      a[1][8],
      a[2][8],
      a[3][8],
      a[4][8],
      a[5][8],
      a[6][8],
      a[7][8],
      1.0,
    ]);
  }

  /// Transforms point [p] through this projective homography.
  Vec2 transform(Vec2 p) {
    final w = values[6] * p.x + values[7] * p.y + values[8];
    if (w.abs() < 1e-12) {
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

    final det = m[0] * c00 + m[1] * c01 + m[2] * c02;
    if (det.abs() < 1e-12) {
      throw StateError('Homography matrix is singular and cannot be inverted.');
    }
    final norm = c22 != 0 ? c22 : det;
    return Homography3x3([
      c00 / norm,
      c10 / norm,
      c20 / norm,
      c01 / norm,
      c11 / norm,
      c21 / norm,
      c02 / norm,
      c12 / norm,
      c22 / norm,
    ]);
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
