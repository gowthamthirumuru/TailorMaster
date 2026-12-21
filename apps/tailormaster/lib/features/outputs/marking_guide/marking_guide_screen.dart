import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../studio/state/studio_session_provider.dart';
import '../output_draft_gate.dart';
import 'marking_diagram_painter.dart';

/// Output #1 — Progressive, interactive Blueprint Marking Guide powered by
/// [MarkingEngine] (`18–24` optimal steps grouped by corner with exact ruler
/// offset dot tables, true 45° corner diagonals, zoom/pan & Full Screen mode).
class MarkingGuideScreen extends ConsumerStatefulWidget {
  const MarkingGuideScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<MarkingGuideScreen> createState() => _MarkingGuideScreenState();
}

class _MarkingGuideScreenState extends ConsumerState<MarkingGuideScreen> {
  final TransformationController _tx = TransformationController();
  String? _selectedPieceId;
  int _stepIndex = 0;
  bool _keepAwake = false;
  bool _isFullscreen = false;
  bool _showPreview = false;
  bool _showStitch = false;
  MarkingPrecision _precision = MarkingPrecision.standard;
  final Set<String> _checkedDots = <String>{};

  @override
  void initState() {
    super.initState();
    final autoAwake = ref.read(appSettingsProvider).keepScreenAwakeInMarking;
    if (autoAwake) {
      _keepAwake = true;
      _setWakelock(true);
    }
  }

  @override
  void dispose() {
    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    if (_keepAwake) {
      _setWakelock(false);
    }
    _tx.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _tx.value = Matrix4.identity();
  }

  void _toggleFullscreen() {
    final next = !_isFullscreen;
    setState(() {
      _isFullscreen = next;
      _tx.value = Matrix4.identity();
    });
    SystemChrome.setEnabledSystemUIMode(
      next ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  Future<void> _setWakelock(bool enable) async {
    try {
      await WakelockPlus.toggle(enable: enable);
    } catch (_) {
      // Platform channel unavailable on headless test hosts or unsupported OS.
    }
  }

  Future<void> _toggleKeepAwake() async {
    final next = !_keepAwake;
    setState(() => _keepAwake = next);
    await _setWakelock(next);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          next
              ? 'Screen will stay awake while marking.'
              : 'Screen sleep normal.',
        ),
      ),
    );
  }

  void _showStitchingOrderSheet() {
    showTmBottomSheet<void>(
      context: context,
      title: 'Easy Stitching Order',
      builder: (ctx) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(TmSpace.md),
        itemCount: kEasyStitchingChecklist.length,
        separatorBuilder: (_, _) => const SizedBox(height: TmSpace.xs),
        itemBuilder: (ctx, i) {
          final item = kEasyStitchingChecklist[i];
          final c = ctx.tmColors;
          return Container(
            padding: const EdgeInsets.all(TmSpace.sm),
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: TmRadius.inputAll,
              border: Border.all(color: c.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: ctx.tmText.titleSmall?.copyWith(
                    color: c.inkPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.detail,
                  style: ctx.tmText.bodySmall?.copyWith(color: c.inkSecondary),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showMaterialsSheet(PatternDocument doc) {
    final hasCollar = doc.pieces.any((p) => p.id.startsWith('collar_'));
    final hasCutouts = doc.pieces.any((p) => p.internalCutouts.isNotEmpty);
    final hasBoning = doc.pieces.any(
      (p) => p.internalLines.any((l) => l.id?.contains('boning') ?? false),
    );
    final items = <(String, String)>[
      ('Main Blouse Fabric', 'Pre-shrunk & pressed flat (0.85 m–1.25 m typical)'),
      ('Cotton Lining (Asthar)', 'Match main yardage; iron lengthwise fold crisp'),
      ('Tailor Chalk & Steel Ruler', 'Sharp chalk edge for thin, exact curve lines'),
      ('Measuring Tape & Shears', 'Pin curves before cutting slippery silk/georgette'),
      if (hasCollar || hasCutouts)
        ('Fusible Canvas / Buckram', 'Required for crisp collars and back-drop windows'),
      if (hasBoning)
        ('Rigilene / Spiral Boning', 'Leave ½" clearance at top & bottom seam edges'),
      ('Hooks, Eyes & Dori', 'Keep matching thread, piping cord & dori ready'),
    ];
    showTmBottomSheet<void>(
      context: context,
      title: 'What You Need Before Marking',
      builder: (ctx) => ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.all(TmSpace.md),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: TmSpace.xs),
        itemBuilder: (ctx, i) {
          final c = ctx.tmColors;
          return Container(
            padding: const EdgeInsets.all(TmSpace.sm),
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              borderRadius: TmRadius.inputAll,
              border: Border.all(color: c.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 18, color: c.primary),
                const SizedBox(width: TmSpace.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        items[i].$1,
                        style: ctx.tmText.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        items[i].$2,
                        style: ctx.tmText.bodySmall?.copyWith(color: c.inkSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    final unit = settings.displayUnit;
    final displayFormat = settings.displayFormat;
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Marking Guide',
      builder: (context, doc, _) {
        final session = ref.watch(studioSessionProvider);
        final plan = const MarkingEngine().generate(
          doc,
          unit: unit,
          useFractions: displayFormat.useFractions,
          precision: _precision,
        );
        final piecePlans = plan.pieces;
        final allSteps = plan.allSteps;

        if (piecePlans.isEmpty || allSteps.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Marking Guide')),
            body: const Center(child: Text('No pattern pieces available.')),
          );
        }

        final activePieceId =
            (_selectedPieceId != null &&
                piecePlans.any((p) => p.pieceId == _selectedPieceId))
            ? _selectedPieceId!
            : piecePlans.first.pieceId;
        final activePieceIdx = piecePlans.indexWhere(
          (p) => p.pieceId == activePieceId,
        );
        final piecePlan = piecePlans[activePieceIdx];
        final piece = doc.pieceById(activePieceId)!;
        final pieceSteps = piecePlan.steps;
        final safeStepIdx = _stepIndex.clamp(0, pieceSteps.length - 1);
        final step = pieceSteps[safeStepIdx];
        final currentKey = step.key;
        final isDone = session.completedMarkingSteps.contains(currentKey);

        final totalDone = allSteps
            .where((s) => session.completedMarkingSteps.contains(s.key))
            .length;
        final progress = totalDone / allSteps.length;

        void goTo(String pieceId, int idx) {
          _resetZoom();
          setState(() {
            _selectedPieceId = pieceId;
            _stepIndex = idx;
          });
        }

        void goPrev() {
          if (safeStepIdx > 0) {
            goTo(activePieceId, safeStepIdx - 1);
          } else if (activePieceIdx > 0) {
            final prev = piecePlans[activePieceIdx - 1];
            goTo(prev.pieceId, prev.steps.length - 1);
          }
        }

        void goNext() {
          if (safeStepIdx < pieceSteps.length - 1) {
            goTo(activePieceId, safeStepIdx + 1);
          } else if (activePieceIdx < piecePlans.length - 1) {
            final next = piecePlans[activePieceIdx + 1];
            goTo(next.pieceId, 0);
          }
        }

        final canPrev = safeStepIdx > 0 || activePieceIdx > 0;
        final canNext =
            safeStepIdx < pieceSteps.length - 1 ||
            activePieceIdx < piecePlans.length - 1;

        final diagramCard = Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // Compact diagram header with Preview, Stitch, Fit & Full Screen
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: TmSpace.xs,
                  vertical: 4,
                ),
                color: c.surfaceMuted,
                child: Row(
                  children: [
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${piece.name} · ${piece.cutInstruction}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tmText.labelMedium?.copyWith(
                          color: c.inkPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _MiniToggleChip(
                      label: 'Preview',
                      selected: _showPreview,
                      onTap: () => setState(() => _showPreview = !_showPreview),
                    ),
                    const SizedBox(width: 4),
                    _MiniToggleChip(
                      label: 'Stitch',
                      selected: _showStitch,
                      onTap: () => setState(() => _showStitch = !_showStitch),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Reset Zoom',
                      onPressed: _resetZoom,
                      icon: const Icon(Icons.fit_screen_outlined, size: 18),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: _isFullscreen
                          ? 'Exit Full Screen'
                          : 'Full Screen',
                      onPressed: _toggleFullscreen,
                      icon: Icon(
                        _isFullscreen
                            ? Icons.fullscreen_exit_rounded
                            : Icons.fullscreen_rounded,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        color: Colors.white,
                        child: InteractiveViewer(
                          transformationController: _tx,
                          minScale: 0.8,
                          maxScale: 5.0,
                          boundaryMargin: const EdgeInsets.all(64),
                          child: CustomPaint(
                            size: Size.infinite,
                            painter: MarkingDiagramPainter(
                              piece: piece,
                              piecePlan: piecePlan,
                              step: step,
                              unit: unit,
                              useFractions: displayFormat.useFractions,
                              checkedDotIds: _checkedDots,
                              showPreviewOutline: _showPreview,
                              showStitchLine: _showStitch,
                              accentColor: c.accent,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Bold Tailor Color Legend pill inside diagram corner
                    Positioned(
                      left: 8,
                      bottom: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: TmRadius.pillAll,
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 2,
                          children: [
                            const _ColorLegend(
                              color: Color(0xFFB45309),
                              label: 'Cut',
                            ),
                            const _ColorLegend(
                              color: Color(0xFF2563EB),
                              label: 'Stitch',
                            ),
                            const _ColorLegend(
                              color: Color(0xFFDC2626),
                              label: 'Fold',
                            ),
                            const _ColorLegend(
                              color: Color(0xFF059669),
                              label: 'Dot',
                            ),
                            if (step.curvePoints.any((d) => d.isSecondary))
                              const _ColorLegend(
                                color: Color(0xFF0284C7),
                                label: 'Back',
                              ),
                            if (step.diagonalGuide != null)
                              const _ColorLegend(
                                color: Color(0xFFDB2777),
                                label: '45°',
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

        final instructionContent = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Step number, action badge, primary dimension & start anchor
                    Wrap(
                      spacing: TmSpace.xs,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isDone
                                ? c.success.withValues(alpha: 0.14)
                                : c.selectedTint,
                            borderRadius: TmRadius.pillAll,
                          ),
                          child: Text(
                            'Step ${step.stepNumber} of ${pieceSteps.length}',
                            style: context.tmText.labelSmall?.copyWith(
                              color: isDone ? c.success : c.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (step.dimensionMm != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.accent.withValues(alpha: 0.14),
                              borderRadius: TmRadius.pillAll,
                            ),
                            child: Text(
                              formatWithDisplayFormat(step.dimensionMm!, displayFormat),
                              style: context.tmText.labelSmall?.copyWith(
                                fontFamily: 'JetBrainsMono',
                                color: c.accentText,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        if (step.startFromText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: c.surfaceMuted,
                              borderRadius: TmRadius.pillAll,
                              border: Border.all(color: c.borderSubtle),
                            ),
                            child: Text(
                              'FROM: ${step.startFromText!}',
                              style: context.tmText.labelSmall?.copyWith(
                                color: c.inkSecondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: TmSpace.sm),
                    Text(
                      step.title,
                      style: context.tmText.titleLarge?.copyWith(
                        color: c.inkPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      step.instruction,
                      style: context.tmText.bodyMedium?.copyWith(
                        color: c.inkPrimary,
                        height: 1.4,
                      ),
                    ),
                    if (step.allowanceNote != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        step.allowanceNote!,
                        style: context.tmText.labelSmall?.copyWith(
                          color: c.inkSecondary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],

                    // Grouped scannable measurement rows
                    if (step.measureRows.isNotEmpty) ...[
                      const SizedBox(height: TmSpace.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: TmSpace.sm,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: c.surfaceMuted,
                          borderRadius: TmRadius.inputAll,
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Column(
                          children: [
                            for (final row in step.measureRows)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            row.label,
                                            style: context.tmText.labelMedium
                                                ?.copyWith(
                                                  color: c.inkPrimary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                          Text(
                                            row.direction,
                                            style: context.tmText.labelSmall
                                                ?.copyWith(
                                                  color: c.inkSecondary,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      row.valueText,
                                      style: context.tmText.labelLarge
                                          ?.copyWith(
                                            fontFamily: 'JetBrainsMono',
                                            color: c.primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],

                    // Highlighted 45° Corner Diagonal guide card
                    if (step.diagonalGuide case final diag?) ...[
                      const SizedBox(height: TmSpace.sm),
                      Container(
                        padding: const EdgeInsets.all(TmSpace.sm),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDF2F8),
                          borderRadius: TmRadius.inputAll,
                          border: Border.all(
                            color: const Color(
                              0xFFDB2777,
                            ).withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.north_east_rounded,
                              size: 18,
                              color: Color(0xFFDB2777),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '45° Diagonal from ${diag.cornerLabel}: measure '
                                '${formatWithDisplayFormat(diag.distanceMm, displayFormat)} diagonally to hit the curve.',
                                style: context.tmText.bodySmall?.copyWith(
                                  color: const Color(0xFF831843),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Interactive check-off Curve Dot Table
                    if (step.curvePoints.isNotEmpty) ...[
                      const SizedBox(height: TmSpace.sm),
                      Text(
                        'Tap each dot after marking it with chalk (${step.curvePoints.first.refAxisLabel})',
                        style: context.tmText.labelSmall?.copyWith(
                          color: c.inkSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: c.borderSubtle),
                          borderRadius: TmRadius.inputAll,
                        ),
                        child: Column(
                          children: [
                            for (var i = 0; i < step.curvePoints.length; i++)
                              () {
                                final dot = step.curvePoints[i];
                                final checked = _checkedDots.contains(dot.id);
                                final dotColor = dot.isSecondary
                                    ? const Color(0xFF0284C7)
                                    : const Color(0xFF059669);
                                return InkWell(
                                  onTap: () {
                                    setState(() {
                                      if (checked) {
                                        _checkedDots.remove(dot.id);
                                      } else {
                                        _checkedDots.add(dot.id);
                                      }
                                    });
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: checked
                                          ? c.success.withValues(alpha: 0.08)
                                          : (i.isEven
                                                ? Colors.transparent
                                                : c.surfaceMuted.withValues(
                                                    alpha: 0.5,
                                                  )),
                                      border: i == step.curvePoints.length - 1
                                          ? null
                                          : Border(
                                              bottom: BorderSide(
                                                color: c.borderSubtle,
                                              ),
                                            ),
                                    ),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: BoxDecoration(
                                            shape: dot.isCornerVertex
                                                ? BoxShape.rectangle
                                                : BoxShape.circle,
                                            borderRadius: dot.isCornerVertex
                                                ? BorderRadius.circular(4)
                                                : null,
                                            color: checked
                                                ? c.success
                                                : dotColor,
                                          ),
                                          alignment: Alignment.center,
                                          child: Text(
                                            checked ? '✓' : dot.tag,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              fontFamily: 'JetBrainsMono',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            dot.isCornerVertex
                                                ? '${dot.alongLabel}  (Corner!)'
                                                : dot.alongLabel,
                                            style: context.tmText.bodySmall
                                                ?.copyWith(
                                                  fontFamily: 'JetBrainsMono',
                                                  color: c.inkPrimary,
                                                  fontWeight: FontWeight.w600,
                                                  decoration: checked
                                                      ? TextDecoration
                                                            .lineThrough
                                                      : null,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          dot.offsetLabel,
                                          style: context.tmText.bodySmall
                                              ?.copyWith(
                                                fontFamily: 'JetBrainsMono',
                                                color: dotColor,
                                                fontWeight: FontWeight.w800,
                                                decoration: checked
                                                    ? TextDecoration.lineThrough
                                                    : null,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }(),
                          ],
                        ),
                      ),
                    ],

                    // Final tape verification checklist on Verify & Cut step
                    if (step.verifyChecks.isNotEmpty) ...[
                      const SizedBox(height: TmSpace.sm),
                      Container(
                        padding: const EdgeInsets.all(TmSpace.sm),
                        decoration: BoxDecoration(
                          color: c.success.withValues(alpha: 0.08),
                          borderRadius: TmRadius.inputAll,
                          border: Border.all(
                            color: c.success.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Verify With Tape Before Cutting',
                              style: context.tmText.labelMedium?.copyWith(
                                color: c.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            for (final check in step.verifyChecks)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2.5,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        check.note == null
                                            ? check.label
                                            : '${check.label} · ${check.note}',
                                        style: context.tmText.bodySmall
                                            ?.copyWith(color: c.inkPrimary),
                                      ),
                                    ),
                                    Text(
                                      check.valueText,
                                      style: context.tmText.bodySmall?.copyWith(
                                        fontFamily: 'JetBrainsMono',
                                        color: c.inkPrimary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],

                    if (step.tip != null) ...[
                      const SizedBox(height: TmSpace.sm),
                      TmBanner(
                        tone: TmBannerTone.info,
                        title: 'Tailor Tip',
                        message: step.tip!,
                      ),
                    ],
                    const SizedBox(height: TmSpace.md),
                    TmButton(
                      label: isDone
                          ? 'Marked Done'
                          : (canNext ? 'Mark Done & Next' : 'Mark Done'),
                      icon: isDone
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      variant: isDone
                          ? TmButtonVariant.secondary
                          : TmButtonVariant.primary,
                      fullWidth: true,
                      onPressed: () {
                        final notifier = ref.read(
                          studioSessionProvider.notifier,
                        );
                        if (isDone) {
                          notifier.toggleMarkingStep(currentKey);
                        } else {
                          notifier.toggleMarkingStep(currentKey);
                          if (canNext) goNext();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: TmSpace.sm),
            OutlinedButton.icon(
              onPressed: _showStitchingOrderSheet,
              icon: const Icon(Icons.checklist_rounded, size: 18),
              label: const Text('View 9-Step Easy Stitching Order'),
            ),
          ],
        );

        final pieceTabs = SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: TmSpace.md),
          child: Row(
            children: [
              for (final pp in piecePlans) ...[
                Builder(
                  builder: (context) {
                    final pDone = pp.steps
                        .where(
                          (s) => session.completedMarkingSteps.contains(s.key),
                        )
                        .length;
                    final selected = pp.pieceId == activePieceId;
                    final allDone =
                        pp.steps.isNotEmpty && pDone == pp.steps.length;
                    return Padding(
                      padding: const EdgeInsets.only(right: TmSpace.xs),
                      child: ChoiceChip(
                        selected: selected,
                        avatar: allDone
                            ? Icon(
                                Icons.check_circle,
                                size: 16,
                                color: c.success,
                              )
                            : null,
                        label: Text(
                          '${pp.pieceName} ($pDone/${pp.steps.length})',
                        ),
                        onSelected: (_) => goTo(pp.pieceId, 0),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );

        return PopScope(
          canPop: !_isFullscreen,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && _isFullscreen) _toggleFullscreen();
          },
          child: Scaffold(
            appBar: _isFullscreen
                ? null
                : AppBar(
                    title: const Text('Marking Guide'),
                    actions: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _precision = _precision == MarkingPrecision.standard
                                ? MarkingPrecision.high
                                : MarkingPrecision.standard;
                          });
                        },
                        child: Text(
                          _precision == MarkingPrecision.standard
                              ? 'Std'
                              : 'Hi',
                          style: context.tmText.labelMedium?.copyWith(
                            fontFamily: 'JetBrainsMono',
                            color: _precision == MarkingPrecision.high
                                ? c.accentText
                                : c.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Switch unit (in → ⅛" → cm)',
                        onPressed: () {
                          final next = switch (displayFormat) {
                            MeasurementDisplayFormat.inchesDecimal =>
                              MeasurementDisplayFormat.inchesFraction,
                            MeasurementDisplayFormat.inchesFraction =>
                              MeasurementDisplayFormat.centimeters,
                            MeasurementDisplayFormat.centimeters =>
                              MeasurementDisplayFormat.inchesDecimal,
                          };
                          ref
                              .read(appSettingsProvider.notifier)
                              .setDisplayFormat(next);
                        },
                        icon: Text(
                          displayFormat.shortLabel,
                          style: context.tmText.labelLarge?.copyWith(
                            fontFamily: 'JetBrainsMono',
                            color: c.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'What You Need Checklist',
                        onPressed: () => _showMaterialsSheet(doc),
                        icon: const Icon(Icons.inventory_2_outlined),
                      ),
                      IconButton(
                        tooltip: _keepAwake
                            ? 'Allow Screen Sleep'
                            : 'Keep Screen On',
                        onPressed: _toggleKeepAwake,
                        icon: Icon(
                          _keepAwake
                              ? Icons.light_mode
                              : Icons.light_mode_outlined,
                          color: _keepAwake ? c.accent : null,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Stitching Order',
                        onPressed: _showStitchingOrderSheet,
                        icon: const Icon(Icons.checklist_rounded),
                      ),
                    ],
                  ),
            body: _isFullscreen
                ? SafeArea(child: diagramCard)
                : Column(
                    children: [
                      // Progress bar header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          TmSpace.md,
                          TmSpace.xs,
                          TmSpace.md,
                          TmSpace.xs,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: TmRadius.pillAll,
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 7,
                                  backgroundColor: c.surfaceMuted,
                                  color: progress >= 1.0 ? c.success : c.accent,
                                ),
                              ),
                            ),
                            const SizedBox(width: TmSpace.sm),
                            Text(
                              '$totalDone / ${allSteps.length}',
                              style: context.tmText.labelMedium?.copyWith(
                                fontFamily: 'JetBrainsMono',
                                color: c.inkPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (totalDone > 0) ...[
                              const SizedBox(width: 4),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Reset Progress',
                                onPressed: () {
                                  setState(() => _checkedDots.clear());
                                  ref
                                      .read(studioSessionProvider.notifier)
                                      .resetMarkingProgress();
                                },
                                icon: const Icon(
                                  Icons.restart_alt_rounded,
                                  size: 18,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      pieceTabs,
                      const SizedBox(height: TmSpace.xs),
                      Expanded(
                        child: split
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  TmSpace.md,
                                  0,
                                  TmSpace.md,
                                  TmSpace.sm,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(flex: 6, child: diagramCard),
                                    const SizedBox(width: TmSpace.md),
                                    Expanded(
                                      flex: 5,
                                      child: SingleChildScrollView(
                                        padding: const EdgeInsets.only(
                                          bottom: 24,
                                        ),
                                        child: instructionContent,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView(
                                padding: const EdgeInsets.fromLTRB(
                                  TmSpace.md,
                                  0,
                                  TmSpace.md,
                                  24,
                                ),
                                children: [
                                  SizedBox(height: 310, child: diagramCard),
                                  const SizedBox(height: TmSpace.sm),
                                  instructionContent,
                                ],
                              ),
                      ),
                    ],
                  ),
            bottomNavigationBar: _isFullscreen
                ? null
                : SafeArea(
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(
                        TmSpace.md,
                        TmSpace.xs,
                        TmSpace.md,
                        TmSpace.sm,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border(top: BorderSide(color: c.borderSubtle)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TmButton(
                              label: 'Prev',
                              icon: Icons.arrow_back_rounded,
                              variant: TmButtonVariant.secondary,
                              fullWidth: true,
                              onPressed: canPrev ? goPrev : null,
                            ),
                          ),
                          const SizedBox(width: TmSpace.sm),
                          Expanded(
                            child: TmButton(
                              label: canNext ? 'Next' : 'Finish',
                              trailingIcon: canNext
                                  ? Icons.arrow_forward_rounded
                                  : Icons.check_rounded,
                              fullWidth: true,
                              onPressed: canNext
                                  ? goNext
                                  : () => Navigator.of(context).maybePop(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}

class _MiniToggleChip extends StatelessWidget {
  const _MiniToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return InkWell(
      onTap: onTap,
      borderRadius: TmRadius.pillAll,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? c.selectedTint : c.surface,
          borderRadius: TmRadius.pillAll,
          border: Border.all(color: selected ? c.primary : c.borderSubtle),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: selected ? c.primary : c.inkSecondary,
          ),
        ),
      ),
    );
  }
}

class _ColorLegend extends StatelessWidget {
  const _ColorLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}
