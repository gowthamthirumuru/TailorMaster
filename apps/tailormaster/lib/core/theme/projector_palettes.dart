import 'package:flutter/material.dart';

/// High-contrast palettes reserved for Phase 10 overhead projector cutting.
enum ProjectorPaletteId {
  dark(
    label: 'Dark (Light Cloth)',
    background: Color(0xFF000000),
    cutLine: Color(0xFFFFFFFF),
    stitchLine: Color(0xFF00E5FF),
    dartLine: Color(0xFFFFD600),
    gridAndText: Color(0xFF94A3B8),
  ),
  light(
    label: 'Light (Dark Cloth)',
    background: Color(0xFFFFFFFF),
    cutLine: Color(0xFF000000),
    stitchLine: Color(0xFFD9006C),
    dartLine: Color(0xFF0055FF),
    gridAndText: Color(0xFF64748B),
  ),
  neonGreen(
    label: 'Neon Green (Prints)',
    background: Color(0xFF000000),
    cutLine: Color(0xFF39FF14),
    stitchLine: Color(0xFFFF3B9A),
    dartLine: Color(0xFFFFE600),
    gridAndText: Color(0xFF6EE7B7),
  );

  const ProjectorPaletteId({
    required this.label,
    required this.background,
    required this.cutLine,
    required this.stitchLine,
    required this.dartLine,
    required this.gridAndText,
  });

  final String label;
  final Color background;
  final Color cutLine;
  final Color stitchLine;
  final Color dartLine;
  final Color gridAndText;
}
