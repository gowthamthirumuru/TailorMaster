import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../../../data/repositories/database_providers.dart';
import '../state/studio_session_provider.dart';
import 'body_diagram_painter.dart';

/// Studio Step 4: Smart Measurement Entry with `Size 28–46` presets,
/// `Body` vs `Stitched Blouse` toggle, `in ↔ cm`, visual body guide,
/// docked `TmTailorKeypad` (`.25/.50/.75`), live validation & Trial saving.
class MeasurementsScreen extends ConsumerStatefulWidget {
  const MeasurementsScreen({super.key});

  @override
  ConsumerState<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends ConsumerState<MeasurementsScreen> {
  BlouseFieldKey _activeField = BlouseFieldKey.length;
  bool _keypadOpen = false;
  String _buffer = '';

  double _readFieldMm(BlouseMeasurements m, BlouseFieldKey key) =>
      switch (key) {
        BlouseFieldKey.length => m.lengthMm,
        BlouseFieldKey.upperChest => m.upperChestMm,
        BlouseFieldKey.centerChest => m.centerChestMm,
        BlouseFieldKey.waist => m.waistMm,
        BlouseFieldKey.fullShoulder => m.fullShoulderMm,
        BlouseFieldKey.strapWidth => m.strapWidthMm,
        BlouseFieldKey.frontNeckDepth => m.frontNeckDepthMm,
        BlouseFieldKey.backNeckDepth => m.backNeckDepthMm,
        BlouseFieldKey.frontDartPoint => m.frontDartPointMm,
        BlouseFieldKey.armholeRound => m.armholeRoundMm,
        BlouseFieldKey.sleeveLength => m.sleeveLengthMm,
        BlouseFieldKey.sleeveRound => m.sleeveRoundMm,
        BlouseFieldKey.middleHandRound => m.middleHandRoundMm,
      };

  BlouseMeasurements _writeFieldMm(
    BlouseMeasurements m,
    BlouseFieldKey key,
    double mm,
  ) => switch (key) {
    BlouseFieldKey.length => m.copyWith(lengthMm: mm),
    BlouseFieldKey.upperChest => m.copyWith(upperChestMm: mm),
    BlouseFieldKey.centerChest => m.copyWith(centerChestMm: mm),
    BlouseFieldKey.waist => m.copyWith(waistMm: mm),
    BlouseFieldKey.fullShoulder => m.copyWith(fullShoulderMm: mm),
    BlouseFieldKey.strapWidth => m.copyWith(strapWidthMm: mm),
    BlouseFieldKey.frontNeckDepth => m.copyWith(frontNeckDepthMm: mm),
    BlouseFieldKey.backNeckDepth => m.copyWith(backNeckDepthMm: mm),
    BlouseFieldKey.frontDartPoint => m.copyWith(frontDartPointMm: mm),
    BlouseFieldKey.armholeRound => m.copyWith(armholeRoundMm: mm),
    BlouseFieldKey.sleeveLength => m.copyWith(sleeveLengthMm: mm),
    BlouseFieldKey.sleeveRound => m.copyWith(sleeveRoundMm: mm),
    BlouseFieldKey.middleHandRound => m.copyWith(middleHandRoundMm: mm),
  };

  String _howToMeasureTip(BlouseFieldKey key) => switch (key) {
    BlouseFieldKey.length =>
      'Measure straight down the back from highest shoulder point (near neck) to desired waist hem.',
    BlouseFieldKey.upperChest =>
      'Wrap tape snugly right under the armpits above the fullest bust curve — keep tape level.',
    BlouseFieldKey.centerChest =>
      'Measure around the fullest part of the bust with 2 fingers relaxed ease.',
    BlouseFieldKey.waist =>
      'Measure around the finished blouse bottom band area (above navel, snug fit).',
    BlouseFieldKey.fullShoulder =>
      'Measure straight across the upper back from one shoulder bone tip to the other.',
    BlouseFieldKey.strapWidth =>
      'Desired finished shoulder strip width after stitching neck and armhole.',
    BlouseFieldKey.frontNeckDepth =>
      'Measure diagonally from shoulder-neck join straight down to desired center-front dip.',
    BlouseFieldKey.backNeckDepth =>
      'Measure diagonally from shoulder-neck join down to desired center-back depth.',
    BlouseFieldKey.frontDartPoint =>
      'From highest shoulder point straight down to the fullest bust apex center.',
    BlouseFieldKey.armholeRound =>
      'Loop tape snugly around the shoulder socket & armpit joint (keep 1 finger inside).',
    BlouseFieldKey.sleeveLength =>
      'From shoulder tip bone straight down the outer arm to desired sleeve hem.',
    BlouseFieldKey.sleeveRound =>
      'Snug circumference around the arm right where the sleeve hem ends.',
    BlouseFieldKey.middleHandRound =>
      'Circumference around the fullest mid-bicep area for comfortable elbow movement.',
  };

  void _autoEstimateFromCore(DisplayUnit unit) {
    final cur = ref.read(studioSessionProvider).measurements;
    final bustIn = mmToInch(cur.centerChestMm);
    var bestSize = kStandardBlouseSizes.first;
    var bestDiff = double.infinity;
    for (final sz in kStandardBlouseSizes) {
      final diff = (sz - bustIn).abs();
      if (diff < bestDiff) {
        bestDiff = diff;
        bestSize = sz;
      }
    }
    final template = standardBlouseMeasurementsForSize(bestSize);
    final updated = template.copyWith(
      lengthMm: cur.lengthMm,
      centerChestMm: cur.centerChestMm,
      waistMm: cur.waistMm,
      source: cur.source,
    );
    ref.read(studioSessionProvider.notifier).updateMeasurements(updated);
    if (_keypadOpen) {
      setState(() {
        _buffer = _formatNum(_readFieldMm(updated, _activeField), unit);
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Estimated secondary fields from Bust $bestSize" — double-check with tape!',
        ),
      ),
    );
  }

  String _formatNum(double mm, DisplayUnit unit) {
    final v = fromMm(mm, unit);
    final s = v.toStringAsFixed(2);
    if (s.endsWith('.00')) return s.substring(0, s.length - 3);
    if (s.endsWith('0')) return s.substring(0, s.length - 1);
    return s;
  }

  void _focusField(BlouseFieldKey field, DisplayUnit unit) {
    final m = ref.read(studioSessionProvider).measurements;
    setState(() {
      _activeField = field;
      _buffer = _formatNum(_readFieldMm(m, field), unit);
      _keypadOpen = true;
    });
  }

  void _commitBuffer(DisplayUnit unit) {
    final parsed = double.tryParse(_buffer);
    if (parsed == null || parsed <= 0) return;
    final m = ref.read(studioSessionProvider).measurements;
    ref
        .read(studioSessionProvider.notifier)
        .updateMeasurements(_writeFieldMm(m, _activeField, toMm(parsed, unit)));
  }

  void _onDigit(String digit, DisplayUnit unit) {
    if (digit == '.' && _buffer.contains('.')) return;
    setState(() {
      if (_buffer.length >= 6) return;
      _buffer = _buffer + digit;
    });
    // Avoid clearing presetSize on an incomplete leading decimal dot.
    if (_buffer == '.') return;
    _commitBuffer(unit);
  }

  void _onBackspace(DisplayUnit unit) {
    if (_buffer.isEmpty) return;
    setState(() {
      _buffer = _buffer.substring(0, _buffer.length - 1);
    });
    if (_buffer.isNotEmpty && _buffer != '.') {
      _commitBuffer(unit);
    }
  }

  void _onQuickFraction(String frac, DisplayUnit unit) {
    final dotIdx = _buffer.indexOf('.');
    final whole = dotIdx >= 0
        ? _buffer.substring(0, dotIdx)
        : (_buffer.isEmpty ? '0' : _buffer);
    setState(() {
      _buffer = '$whole$frac';
    });
    _commitBuffer(unit);
  }

  void _stepField(int delta, DisplayUnit unit) {
    const all = BlouseFieldKey.values;
    final nextIdx = (all.indexOf(_activeField) + delta) % all.length;
    final wrapped = nextIdx < 0 ? all.length - 1 : nextIdx;
    _focusField(all[wrapped], unit);
  }

  Future<void> _saveTrialProfile() async {
    final session = ref.read(studioSessionProvider);
    final labelCtrl = TextEditingController(text: 'Trial 1');
    final noteCtrl = TextEditingController();
    try {
      final confirmed = await showTmBottomSheet<bool>(
        context: context,
        title: 'Save Measurement Profile',
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: labelCtrl,
                decoration: const InputDecoration(
                  labelText: 'Profile / Trial Label',
                  hintText: 'Regular / Trial 1 / Wedding',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.sm),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fit Notes (optional)',
                  hintText: 'e.g. Slight extra ease at armhole',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.md),
              TmButton(
                label: 'Save Profile',
                fullWidth: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      );

      if (confirmed != true || !mounted) return;
      await ref
          .read(tailorRepositoryProvider)
          .saveMeasurementProfile(
            customerId: session.customerId,
            label: labelCtrl.text.trim().isEmpty
                ? 'Saved Fit'
                : labelCtrl.text.trim(),
            measurements: session.measurements,
            presetSize: session.presetSize,
            notes: noteCtrl.text,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Measurement profile saved offline.')),
      );
    } finally {
      labelCtrl.dispose();
      noteCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final settings = ref.watch(appSettingsProvider);
    final unit = settings.displayUnit;
    final unitLabel = unit == DisplayUnit.inches ? 'in' : 'cm';
    final notifier = ref.read(studioSessionProvider.notifier);
    final m = session.measurements;

    final diagnostics = validateBlouseMeasurements(
      lengthMm: m.lengthMm,
      upperChestMm: m.upperChestMm,
      centerChestMm: m.centerChestMm,
      waistMm: m.waistMm,
      fullShoulderMm: m.fullShoulderMm,
      strapWidthMm: m.strapWidthMm,
      frontNeckDepthMm: m.frontNeckDepthMm,
      backNeckDepthMm: m.backNeckDepthMm,
      frontDartPointMm: m.frontDartPointMm,
      armholeRoundMm: m.armholeRoundMm,
      sleeveLengthMm: m.sleeveLengthMm,
      sleeveRoundMm: m.sleeveRoundMm,
      middleHandRoundMm: m.middleHandRoundMm,
      source: m.source,
    );
    final hasErrors = diagnostics.any(
      (d) => d.severity == DiagnosticSeverity.error,
    );

    TmFieldStatus statusFor(BlouseFieldKey key) {
      final hits = diagnostics.where((d) => d.field == key.name);
      if (hits.any((d) => d.severity == DiagnosticSeverity.error)) {
        return TmFieldStatus.error;
      }
      if (hits.any((d) => d.severity == DiagnosticSeverity.warning)) {
        return TmFieldStatus.warning;
      }
      return TmFieldStatus.normal;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Measurements'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: TmSpace.sm),
            child: SegmentedButton<DisplayUnit>(
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: const [
                ButtonSegment(value: DisplayUnit.inches, label: Text('in')),
                ButtonSegment(
                  value: DisplayUnit.centimeters,
                  label: Text('cm'),
                ),
              ],
              selected: {unit},
              onSelectionChanged: (s) {
                ref.read(appSettingsProvider.notifier).setDisplayUnit(s.first);
                if (_keypadOpen) {
                  setState(() {
                    _buffer = _formatNum(
                      _readFieldMm(m, _activeField),
                      s.first,
                    );
                  });
                }
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: context.sizeClass.usesSplitPane
                    ? Padding(
                        padding: const EdgeInsets.all(TmSpace.md),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 340,
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: DropdownButtonFormField<int>(
                                            key: ValueKey(session.presetSize),
                                            initialValue: int.tryParse(
                                              session.presetSize ?? '',
                                            ),
                                            decoration: const InputDecoration(
                                              labelText: 'Preset Size',
                                              border: OutlineInputBorder(),
                                              isDense: true,
                                            ),
                                            hint: const Text('Custom'),
                                            items: [
                                              for (final sz
                                                  in kStandardBlouseSizes)
                                                DropdownMenuItem(
                                                  value: sz,
                                                  child: Text('Size - $sz"'),
                                                ),
                                            ],
                                            onChanged: (sz) {
                                              if (sz != null) {
                                                notifier.applyPresetSize(sz);
                                                if (_keypadOpen) {
                                                  final nextM = ref
                                                      .read(
                                                        studioSessionProvider,
                                                      )
                                                      .measurements;
                                                  setState(() {
                                                    _buffer = _formatNum(
                                                      _readFieldMm(
                                                        nextM,
                                                        _activeField,
                                                      ),
                                                      unit,
                                                    );
                                                  });
                                                }
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: TmSpace.xs),
                                    SizedBox(
                                      width: double.infinity,
                                      child: SegmentedButton<MeasureSource>(
                                        style: const ButtonStyle(
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        segments: const [
                                          ButtonSegment(
                                            value: MeasureSource.body,
                                            label: Text('Body'),
                                          ),
                                          ButtonSegment(
                                            value:
                                                MeasureSource.stitchedGarment,
                                            label: Text('Old Blouse'),
                                          ),
                                        ],
                                        selected: {m.source},
                                        onSelectionChanged: (s) =>
                                            notifier.setMeasureSource(s.first),
                                      ),
                                    ),
                                    const SizedBox(height: TmSpace.sm),
                                    BodyDiagramGuide(activeField: _activeField),
                                    const SizedBox(height: TmSpace.sm),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: TmButton(
                                            label: 'Save Profile',
                                            variant: TmButtonVariant.secondary,
                                            icon: Icons.bookmark_add_outlined,
                                            onPressed: _saveTrialProfile,
                                          ),
                                        ),
                                        const SizedBox(width: TmSpace.xs),
                                        Expanded(
                                          child: TmButton(
                                            label: unit == DisplayUnit.inches
                                                ? 'Reset 36"'
                                                : 'Reset 36',
                                            variant: TmButtonVariant.ghost,
                                            icon: Icons.refresh,
                                            onPressed: () {
                                              notifier.applyPresetSize(36);
                                              if (_keypadOpen) {
                                                final nextM = ref
                                                    .read(studioSessionProvider)
                                                    .measurements;
                                                setState(() {
                                                  _buffer = _formatNum(
                                                    _readFieldMm(
                                                      nextM,
                                                      _activeField,
                                                    ),
                                                    unit,
                                                  );
                                                });
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: TmSpace.lg),
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        final cols = constraints.maxWidth >= 560
                                            ? 3
                                            : 2;
                                        const spacing = 10.0;
                                        final itemW =
                                            (constraints.maxWidth -
                                                spacing * (cols - 1)) /
                                            cols;
                                        return Wrap(
                                          spacing: spacing,
                                          runSpacing: spacing,
                                          children: [
                                            for (final field
                                                in BlouseFieldKey.values)
                                              SizedBox(
                                                width: itemW,
                                                child: TmMeasurementField(
                                                  label: field.label,
                                                  valueText:
                                                      _keypadOpen &&
                                                          _activeField == field
                                                      ? _buffer
                                                      : _formatNum(
                                                          _readFieldMm(
                                                            m,
                                                            field,
                                                          ),
                                                          unit,
                                                        ),
                                                  unitLabel: unitLabel,
                                                  isFocused:
                                                      _keypadOpen &&
                                                      _activeField == field,
                                                  status: statusFor(field),
                                                  onTap: () =>
                                                      _focusField(field, unit),
                                                ),
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                    if (diagnostics.isNotEmpty) ...[
                                      const SizedBox(height: TmSpace.md),
                                      for (final d in diagnostics)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: TmSpace.xs,
                                          ),
                                          child: TmBanner(
                                            tone: switch (d.severity) {
                                              DiagnosticSeverity.error =>
                                                TmBannerTone.error,
                                              DiagnosticSeverity.warning =>
                                                TmBannerTone.warning,
                                              DiagnosticSeverity.info =>
                                                TmBannerTone.info,
                                            },
                                            message: d.suggestion == null
                                                ? d.message
                                                : '${d.message} ${d.suggestion}',
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(TmSpace.md),
                        children: [
                          // Size preset + Body vs Stitched Blouse toggle
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<int>(
                                  key: ValueKey(session.presetSize),
                                  initialValue: int.tryParse(
                                    session.presetSize ?? '',
                                  ),
                                  decoration: const InputDecoration(
                                    labelText: 'Preset Size',
                                    border: OutlineInputBorder(),
                                    isDense: true,
                                  ),
                                  hint: const Text('Custom'),
                                  items: [
                                    for (final sz in kStandardBlouseSizes)
                                      DropdownMenuItem(
                                        value: sz,
                                        child: Text('Size - $sz"'),
                                      ),
                                  ],
                                  onChanged: (sz) {
                                    if (sz != null) {
                                      notifier.applyPresetSize(sz);
                                      if (_keypadOpen) {
                                        final nextM = ref
                                            .read(studioSessionProvider)
                                            .measurements;
                                        setState(() {
                                          _buffer = _formatNum(
                                            _readFieldMm(nextM, _activeField),
                                            unit,
                                          );
                                        });
                                      }
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: TmSpace.sm),
                              Expanded(
                                child: SegmentedButton<MeasureSource>(
                                  style: const ButtonStyle(
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  segments: const [
                                    ButtonSegment(
                                      value: MeasureSource.body,
                                      label: Text('Body'),
                                    ),
                                    ButtonSegment(
                                      value: MeasureSource.stitchedGarment,
                                      label: Text('Old Blouse'),
                                    ),
                                  ],
                                  selected: {m.source},
                                  onSelectionChanged: (s) =>
                                      notifier.setMeasureSource(s.first),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: TmSpace.sm),
                          BodyDiagramGuide(activeField: _activeField),
                          const SizedBox(height: TmSpace.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: context.tmColors.selectedTint,
                              borderRadius: TmRadius.inputAll,
                              border: Border.all(
                                color: context.tmColors.primary.withValues(
                                  alpha: 0.25,
                                ),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.tips_and_updates_outlined,
                                  size: 16,
                                  color: context.tmColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'How to measure ${_activeField.label}: ${_howToMeasureTip(_activeField)}',
                                    style: context.tmText.bodySmall?.copyWith(
                                      color: context.tmColors.inkPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: ActionChip(
                              avatar: Icon(
                                Icons.auto_fix_high_rounded,
                                size: 15,
                                color: context.tmColors.primary,
                              ),
                              label: const Text(
                                'Auto-Estimate from Bust / Waist / Length',
                              ),
                              onPressed: () => _autoEstimateFromCore(unit),
                            ),
                          ),
                          const SizedBox(height: TmSpace.md),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final cols = constraints.maxWidth >= 600 ? 3 : 2;
                              const spacing = 10.0;
                              final itemW =
                                  (constraints.maxWidth -
                                      spacing * (cols - 1)) /
                                  cols;
                              return Wrap(
                                spacing: spacing,
                                runSpacing: spacing,
                                children: [
                                  for (final field in BlouseFieldKey.values)
                                    SizedBox(
                                      width: itemW,
                                      child: TmMeasurementField(
                                        label: field.label,
                                        valueText:
                                            _keypadOpen && _activeField == field
                                            ? _buffer
                                            : _formatNum(
                                                _readFieldMm(m, field),
                                                unit,
                                              ),
                                        unitLabel: unitLabel,
                                        isFocused:
                                            _keypadOpen &&
                                            _activeField == field,
                                        status: statusFor(field),
                                        onTap: () => _focusField(field, unit),
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                          if (diagnostics.isNotEmpty) ...[
                            const SizedBox(height: TmSpace.md),
                            for (final d in diagnostics) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  bottom: TmSpace.xs,
                                ),
                                child: TmBanner(
                                  tone: switch (d.severity) {
                                    DiagnosticSeverity.error =>
                                      TmBannerTone.error,
                                    DiagnosticSeverity.warning =>
                                      TmBannerTone.warning,
                                    DiagnosticSeverity.info =>
                                      TmBannerTone.info,
                                  },
                                  message: d.suggestion == null
                                      ? d.message
                                      : '${d.message} ${d.suggestion}',
                                ),
                              ),
                            ],
                          ],
                          const SizedBox(height: TmSpace.sm),
                          Row(
                            children: [
                              Expanded(
                                child: TmButton(
                                  label: 'Save Profile',
                                  variant: TmButtonVariant.secondary,
                                  icon: Icons.bookmark_add_outlined,
                                  onPressed: _saveTrialProfile,
                                ),
                              ),
                              const SizedBox(width: TmSpace.sm),
                              Expanded(
                                child: TmButton(
                                  label: unit == DisplayUnit.inches
                                      ? 'Reset 36"'
                                      : 'Reset 36',
                                  variant: TmButtonVariant.ghost,
                                  icon: Icons.refresh,
                                  onPressed: () {
                                    notifier.applyPresetSize(36);
                                    if (_keypadOpen) {
                                      final nextM = ref
                                          .read(studioSessionProvider)
                                          .measurements;
                                      setState(() {
                                        _buffer = _formatNum(
                                          _readFieldMm(nextM, _activeField),
                                          unit,
                                        );
                                      });
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
          ),
          if (_keypadOpen)
            TmTailorKeypad(
              showFractions: unit == DisplayUnit.inches,
              onDigit: (d) => _onDigit(d, unit),
              onBackspace: () => _onBackspace(unit),
              onQuickFraction: (f) => _onQuickFraction(f, unit),
              onPrev: () => _stepField(-1, unit),
              onNext: () => _stepField(1, unit),
              onDone: () => setState(() => _keypadOpen = false),
            )
          else
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.all(TmSpace.md),
                decoration: BoxDecoration(
                  color: context.tmColors.surface,
                  border: Border(
                    top: BorderSide(color: context.tmColors.borderSubtle),
                  ),
                ),
                child: TmButton(
                  label: 'Get Pattern',
                  icon: Icons.auto_awesome,
                  trailingIcon: Icons.arrow_forward,
                  fullWidth: true,
                  onPressed: hasErrors
                      ? null
                      : () async {
                          await notifier.saveDraft();
                          if (context.mounted) context.push('/studio/canvas');
                        },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
