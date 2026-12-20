import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/export_helpers.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/database_providers.dart';
import '../output_draft_gate.dart';

enum _VectorFormat { svg, dxf, plt }

/// Output #5 — Plotter, Laser & CAD Vector Export (`.svg`, ASTM D6673 `.dxf`,
/// HPGL `.plt`) with layer switches, curve tolerance, cut-length readout, and share.
class VectorExportScreen extends ConsumerStatefulWidget {
  const VectorExportScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<VectorExportScreen> createState() => _VectorExportScreenState();
}

class _VectorExportScreenState extends ConsumerState<VectorExportScreen> {
  _VectorFormat _format = _VectorFormat.dxf;
  double _toleranceMm = 0.1;
  bool _includeCut = true;
  bool _includeStitch = true;
  bool _includeDarts = true;
  bool _includeNotches = true;
  bool _includeGrain = true;
  bool _includeFold = true;
  bool _includeLabels = true;
  bool _busy = false;

  VectorExportResult _generate(PatternDocument doc) {
    final opts = VectorExportOptions(
      includeCut: _includeCut,
      includeStitch: _includeStitch,
      includeDarts: _includeDarts,
      includeNotches: _includeNotches,
      includeGrain: _includeGrain,
      includeFold: _includeFold,
      includeLabels: _includeLabels,
      flattenToleranceMm: _toleranceMm,
    );
    return switch (_format) {
      _VectorFormat.svg => exportPatternToSvg(doc, options: opts),
      _VectorFormat.dxf => exportPatternToDxf(doc, options: opts),
      _VectorFormat.plt => exportPatternToHpgl(doc, options: opts),
    };
  }

  Future<void> _share(PatternDocument doc, VectorExportResult res) async {
    setState(() => _busy = true);
    try {
      final bytes = Uint8List.fromList(utf8.encode(res.content));
      final name = '${sanitizeExportFilename(doc.title)}.${res.extension}';
      final shareOrigin = shareOriginFor(context);
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [XFile.fromData(bytes, mimeType: res.mimeType, name: name)],
          text:
              '${doc.title} — 1:1 millimeter ${res.extension.toUpperCase()} export.',
        ),
      );
      try {
        await ref
            .read(tailorRepositoryProvider)
            .logExport(
              draftId: widget.draftId,
              format: 'vector_${res.extension}',
              settings: {
                'toleranceMm': _toleranceMm,
                'entities': res.entityCount,
                'cutLengthMm': res.totalCutLengthMm,
              },
            );
      } catch (e) {
        debugPrint('TailorMaster: could not log vector export: $e');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not share file: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Plotter & Laser Exports',
      builder: (context, doc, _) {
        final res = _generate(doc);
        final sizeKb = (utf8.encode(res.content).length / 1024.0)
            .toStringAsFixed(1);
        final cutLenM = (res.totalCutLengthMm / 1000.0).toStringAsFixed(2);
        final previewText = res.content.runes.length > 480
            ? '${String.fromCharCodes(res.content.runes.take(480))}\n...'
            : res.content;

        return Scaffold(
          appBar: AppBar(title: const Text('Plotter & Laser Exports')),
          body: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.sizeClass.usesSplitPane ? 1080 : 720,
              ),
              child: ListView(
                padding: const EdgeInsets.all(TmSpace.md),
                children: [
                  const TmBanner(
                    tone: TmBannerTone.info,
                    title: 'True 1:1 Millimeter Output',
                    message:
                        'DXF declares official ASTM D6673 layers (1 Cut, 4 Notch, 7 Grain, 8 Internal, 11 Cutout, 13 Drill, 14 Stitch). HPGL uses 40 units/mm.',
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TmSpace.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Format',
                            style: context.tmText.labelLarge?.copyWith(
                              color: c.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<_VectorFormat>(
                              segments: const [
                                ButtonSegment(
                                  value: _VectorFormat.dxf,
                                  label: Text('.dxf'),
                                ),
                                ButtonSegment(
                                  value: _VectorFormat.svg,
                                  label: Text('.svg'),
                                ),
                                ButtonSegment(
                                  value: _VectorFormat.plt,
                                  label: Text('.plt'),
                                ),
                              ],
                              selected: {_format},
                              onSelectionChanged: (s) =>
                                  setState(() => _format = s.first),
                            ),
                          ),
                          const SizedBox(height: TmSpace.sm),
                          Text(
                            'Curve Flattening Tolerance',
                            style: context.tmText.labelLarge?.copyWith(
                              color: c.inkPrimary,
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<double>(
                              segments: const [
                                ButtonSegment(
                                  value: 0.05,
                                  label: Text('0.05 mm'),
                                ),
                                ButtonSegment(
                                  value: 0.1,
                                  label: Text('0.1 mm'),
                                ),
                                ButtonSegment(
                                  value: 0.25,
                                  label: Text('0.25 mm'),
                                ),
                              ],
                              selected: {_toleranceMm},
                              onSelectionChanged: (s) =>
                                  setState(() => _toleranceMm = s.first),
                            ),
                          ),
                          const Divider(height: TmSpace.lg),
                          Wrap(
                            spacing: TmSpace.xs,
                            runSpacing: TmSpace.xs,
                            children: [
                              FilterChip(
                                label: const Text('Cut (1)'),
                                selected: _includeCut,
                                onSelected: (v) =>
                                    setState(() => _includeCut = v),
                              ),
                              FilterChip(
                                label: const Text('Stitch (14)'),
                                selected: _includeStitch,
                                onSelected: (v) =>
                                    setState(() => _includeStitch = v),
                              ),
                              FilterChip(
                                label: const Text('Darts (8/13)'),
                                selected: _includeDarts,
                                onSelected: (v) =>
                                    setState(() => _includeDarts = v),
                              ),
                              FilterChip(
                                label: const Text('Notches (4)'),
                                selected: _includeNotches,
                                onSelected: (v) =>
                                    setState(() => _includeNotches = v),
                              ),
                              FilterChip(
                                label: const Text('Grain (7)'),
                                selected: _includeGrain,
                                onSelected: (v) =>
                                    setState(() => _includeGrain = v),
                              ),
                              FilterChip(
                                label: const Text('Fold (8)'),
                                selected: _includeFold,
                                onSelected: (v) =>
                                    setState(() => _includeFold = v),
                              ),
                              FilterChip(
                                label: const Text('Labels (1)'),
                                selected: _includeLabels,
                                onSelected: (v) =>
                                    setState(() => _includeLabels = v),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(TmSpace.md),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _Stat(label: 'Cut Length', value: '$cutLenM m'),
                          _Stat(label: 'Entities', value: '${res.entityCount}'),
                          _Stat(label: 'File Size', value: '$sizeKb KB'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.sm),
                  Container(
                    padding: const EdgeInsets.all(TmSpace.sm),
                    decoration: BoxDecoration(
                      color: c.surfaceMuted,
                      borderRadius: TmRadius.inputAll,
                      border: Border.all(color: c.borderSubtle),
                    ),
                    child: Text(
                      previewText,
                      maxLines: 8,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'JetBrainsMono',
                        fontSize: 11,
                        color: c.inkSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: TmSpace.md),
                  TmButton(
                    label: 'Export & Share .${res.extension.toUpperCase()}',
                    icon: Icons.share_outlined,
                    isLoading: _busy,
                    fullWidth: true,
                    onPressed: _busy ? null : () => _share(doc, res),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Column(
      children: [
        Text(
          value,
          style: context.tmText.titleMedium?.copyWith(
            fontFamily: 'JetBrainsMono',
            color: c.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: context.tmText.labelSmall?.copyWith(color: c.inkSecondary),
        ),
      ],
    );
  }
}
