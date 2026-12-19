import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../studio/state/studio_session_provider.dart';
import '../../studio/step5_pattern_canvas/pattern_painter.dart';
import '../output_draft_gate.dart';

/// Output #1 — Interactive zero-hardware step-by-step chalk-marking guide.
/// Focuses one pattern piece at a time with highlighted anchors/lines,
/// persisted completion checkmarks, wake-lock toggle, and easy-stitching order.
class MarkingGuideScreen extends ConsumerStatefulWidget {
  const MarkingGuideScreen({super.key, required this.draftId});

  final String draftId;

  @override
  ConsumerState<MarkingGuideScreen> createState() => _MarkingGuideScreenState();
}

class _MarkingGuideScreenState extends ConsumerState<MarkingGuideScreen> {
  String? _selectedPieceId;
  int _stepIndex = 0;
  bool _keepAwake = false;

  @override
  void dispose() {
    if (_keepAwake) {
      _setWakelock(false);
    }
    super.dispose();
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

  String _stepKey(MarkingStep s) => '${s.pieceId}:${s.stepNumber}';

  @override
  Widget build(BuildContext context) {
    final unit = ref.watch(appSettingsProvider).displayUnit;
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    return OutputDraftGate(
      draftId: widget.draftId,
      screenTitle: 'Marking Guide',
      builder: (context, doc, _) {
        final session = ref.watch(studioSessionProvider);
        final allSteps = generateMarkingSteps(doc, unit: unit);
        final pieces = doc.pieces;
        if (pieces.isEmpty || allSteps.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Marking Guide')),
            body: const Center(child: Text('No pattern pieces available.')),
          );
        }

        final activePieceId =
            (_selectedPieceId != null &&
                pieces.any((p) => p.id == _selectedPieceId))
            ? _selectedPieceId!
            : pieces.first.id;
        final activePieceIdx = pieces.indexWhere((p) => p.id == activePieceId);
        final activePiece = pieces[activePieceIdx];
        final pieceSteps = markingStepsForPiece(allSteps, activePieceId);
        final safeStepIdx = _stepIndex.clamp(0, pieceSteps.length - 1);
        final step = pieceSteps[safeStepIdx];
        final currentKey = _stepKey(step);
        final isDone = session.completedMarkingSteps.contains(currentKey);

        final totalDone = allSteps
            .where((s) => session.completedMarkingSteps.contains(_stepKey(s)))
            .length;
        final progress = totalDone / allSteps.length;

        void goPrev() {
          if (safeStepIdx > 0) {
            setState(() => _stepIndex = safeStepIdx - 1);
          } else if (activePieceIdx > 0) {
            final prevPiece = pieces[activePieceIdx - 1];
            final prevSteps = markingStepsForPiece(allSteps, prevPiece.id);
            setState(() {
              _selectedPieceId = prevPiece.id;
              _stepIndex = (prevSteps.length - 1).clamp(0, prevSteps.length);
            });
          }
        }

        void goNext() {
          if (safeStepIdx < pieceSteps.length - 1) {
            setState(() => _stepIndex = safeStepIdx + 1);
          } else if (activePieceIdx < pieces.length - 1) {
            final nextPiece = pieces[activePieceIdx + 1];
            setState(() {
              _selectedPieceId = nextPiece.id;
              _stepIndex = 0;
            });
          }
        }

        final canPrev = safeStepIdx > 0 || activePieceIdx > 0;
        final canNext =
            safeStepIdx < pieceSteps.length - 1 ||
            activePieceIdx < pieces.length - 1;

        final diagramCard = Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: TmSpace.sm,
                  vertical: 6,
                ),
                color: c.surfaceMuted,
                child: Row(
                  children: [
                    Icon(Icons.crop_free_rounded, size: 16, color: c.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${activePiece.name} · ${activePiece.cutInstruction}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tmText.labelMedium?.copyWith(
                          color: c.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      activePiece.grainType == GrainType.crossBias45
                          ? '45° BIAS'
                          : 'STRAIGHT',
                      style: context.tmText.labelSmall?.copyWith(
                        color: c.accentText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: c.canvas,
                  padding: const EdgeInsets.all(TmSpace.sm),
                  child: CustomPaint(
                    painter: PatternPainter(
                      document: doc,
                      unit: unit,
                      mode: PatternRenderMode.markingFocus,
                      focusPieceId: activePiece.id,
                      highlightPath: step.highlightPath,
                      highlightPoint: step.highlightPoint,
                      highlightLabel: step.targetAnchor ?? step.referenceAnchor,
                      accentColor: c.accent,
                      worldPaddingMm: 45,
                    ),
                  ),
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
                              formatMeasurement(step.dimensionMm!, unit),
                              style: context.tmText.labelSmall?.copyWith(
                                fontFamily: 'JetBrainsMono',
                                color: c.accentText,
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
                    const SizedBox(height: TmSpace.xs),
                    Text(
                      step.instruction,
                      style: context.tmText.bodyLarge?.copyWith(
                        color: c.inkPrimary,
                        height: 1.4,
                      ),
                    ),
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
                      label: isDone ? 'Marked Done' : 'Mark Done',
                      icon: isDone
                          ? Icons.check_circle_rounded
                          : Icons.check_circle_outline_rounded,
                      variant: isDone
                          ? TmButtonVariant.secondary
                          : TmButtonVariant.primary,
                      fullWidth: true,
                      onPressed: () {
                        ref
                            .read(studioSessionProvider.notifier)
                            .toggleMarkingStep(currentKey);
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
              for (final p in pieces) ...[
                Builder(
                  builder: (context) {
                    final pSteps = markingStepsForPiece(allSteps, p.id);
                    final pDone = pSteps
                        .where(
                          (s) => session.completedMarkingSteps.contains(
                            _stepKey(s),
                          ),
                        )
                        .length;
                    final selected = p.id == activePieceId;
                    final allDone = pSteps.isNotEmpty && pDone == pSteps.length;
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
                        label: Text('${p.name} ($pDone/${pSteps.length})'),
                        onSelected: (_) {
                          setState(() {
                            _selectedPieceId = p.id;
                            _stepIndex = 0;
                          });
                        },
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Marking Guide'),
            actions: [
              IconButton(
                tooltip: unit == DisplayUnit.inches
                    ? 'Switch to cm'
                    : 'Switch to inches',
                onPressed: () {
                  final next = unit == DisplayUnit.inches
                      ? DisplayUnit.centimeters
                      : DisplayUnit.inches;
                  ref.read(appSettingsProvider.notifier).setDisplayUnit(next);
                },
                icon: Text(
                  unit == DisplayUnit.inches ? 'in' : 'cm',
                  style: context.tmText.labelLarge?.copyWith(
                    fontFamily: 'JetBrainsMono',
                    color: c.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: _keepAwake ? 'Allow Screen Sleep' : 'Keep Screen On',
                onPressed: _toggleKeepAwake,
                icon: Icon(
                  _keepAwake ? Icons.light_mode : Icons.light_mode_outlined,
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
          body: Column(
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
                        onPressed: () => ref
                            .read(studioSessionProvider.notifier)
                            .resetMarkingProgress(),
                        icon: const Icon(Icons.restart_alt_rounded, size: 18),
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
                          TmSpace.sm,
                        ),
                        children: [
                          SizedBox(height: 230, child: diagramCard),
                          const SizedBox(height: TmSpace.sm),
                          instructionContent,
                        ],
                      ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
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
        );
      },
    );
  }
}
