import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../state/studio_session_provider.dart';
import '../step2_sketch_preview/fabric_swatches.dart';
import '../step2_sketch_preview/technical_sketch_painter.dart';

enum _StyleTab { body, sleeve, frontNeck, backNeck, fit }

/// Studio Step 1: Modular Blouse Style Builder.
/// - Compact phone: focused single-pane grid + sticky preview breadcrumb CTA
/// - Tablet (`>= 840dp`): live Front/Back Technical Sketch right beside grid!
class StyleBuilderScreen extends ConsumerStatefulWidget {
  const StyleBuilderScreen({super.key});

  @override
  ConsumerState<StyleBuilderScreen> createState() => _StyleBuilderScreenState();
}

class _StyleBuilderScreenState extends ConsumerState<StyleBuilderScreen> {
  _StyleTab _tab = _StyleTab.body;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    final notifier = ref.read(studioSessionProvider.notifier);
    final c = context.tmColors;
    final split = context.sizeClass.usesSplitPane;

    final boatMismatch =
        session.frontNeckStyle == BasicNeckStyle.boat &&
        session.backNeckStyle == BasicNeckStyle.uDeep;

    final builderPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            TmSpace.md,
            TmSpace.sm,
            TmSpace.md,
            0,
          ),
          child: Wrap(
            spacing: TmSpace.xs,
            runSpacing: TmSpace.xs,
            children: const [
              _CategoryPill(label: 'Blouse', active: true),
              _CategoryPill(label: 'Churidar · Soon', active: false),
              _CategoryPill(label: 'Kids · Soon', active: false),
            ],
          ),
        ),
        const SizedBox(height: TmSpace.sm),
        TmFilterChipRow<_StyleTab>(
          items: _StyleTab.values,
          selected: _tab,
          labelOf: (t) => switch (t) {
            _StyleTab.body => 'Body',
            _StyleTab.sleeve => 'Sleeve',
            _StyleTab.frontNeck => 'Front Neck',
            _StyleTab.backNeck => 'Back Neck',
            _StyleTab.fit => 'Fit Preset',
          },
          onSelected: (t) => setState(() {
            _tab = t;
            _search = '';
          }),
        ),
        if (_tab != _StyleTab.fit) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              TmSpace.md,
              TmSpace.sm,
              TmSpace.md,
              0,
            ),
            child: TextField(
              onChanged: (v) =>
                  setState(() => _search = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search, size: 20),
                hintText: 'Search styles...',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
        ],
        if (boatMismatch)
          const Padding(
            padding: EdgeInsets.fromLTRB(TmSpace.md, TmSpace.sm, TmSpace.md, 0),
            child: TmBanner(
              tone: TmBannerTone.info,
              message:
                  'Boat neck front pairs best with Boat or Close back to keep '
                  'shoulders balanced.',
            ),
          ),
        const SizedBox(height: TmSpace.sm),
        Expanded(
          child: switch (_tab) {
            _StyleTab.body => _BodyTab(
              session: session,
              search: _search,
              notifier: notifier,
            ),
            _StyleTab.sleeve => _SleeveTab(
              session: session,
              search: _search,
              notifier: notifier,
            ),
            _StyleTab.frontNeck => _NeckTab(
              isFront: true,
              session: session,
              search: _search,
              notifier: notifier,
            ),
            _StyleTab.backNeck => _NeckTab(
              isFront: false,
              session: session,
              search: _search,
              notifier: notifier,
            ),
            _StyleTab.fit => _FitPresetTab(
              session: session,
              notifier: notifier,
            ),
          },
        ),
        Container(
          padding: const EdgeInsets.all(TmSpace.md),
          decoration: BoxDecoration(
            color: c.surface,
            border: Border(top: BorderSide(color: c.borderSubtle)),
          ),
          child: SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${session.opening.code} · ${session.hasPatti ? "WP" : "WOP"} · '
                        '${session.sleeveStyle.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tmText.titleMedium?.copyWith(
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        '${session.frontNeckStyle.label} / ${session.backNeckStyle.label}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tmText.labelSmall?.copyWith(
                          color: c.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: TmSpace.sm),
                TmButton(
                  label: 'Preview',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: () => context.push('/studio/preview'),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Blouse Style Builder')),
      body: split
          ? Row(
              children: [
                SizedBox(width: 460, child: builderPane),
                const VerticalDivider(width: 1),
                Expanded(child: _LiveSplitSketch(session: session)),
              ],
            )
          : builderPane,
    );
  }
}

class _BodyTab extends StatelessWidget {
  const _BodyTab({
    required this.session,
    required this.search,
    required this.notifier,
  });

  final StudioSessionState session;
  final String search;
  final StudioSessionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final items =
        [
              (
                family: BlouseFamily.threeDart,
                title: '3-Dart Basic',
                badges: ['Classic', session.opening.code],
                ready: true,
              ),
              (
                family: BlouseFamily.fourDart,
                title: '4-Dart Fitted',
                badges: ['Side Dart', session.opening.code],
                ready: true,
              ),
              (
                family: BlouseFamily.princess,
                title: 'Princess Cut',
                badges: ['2-Panel', session.opening.code],
                ready: true,
              ),
              (
                family: BlouseFamily.katori,
                title: 'Katori Cup',
                badges: const ['45° Bias', 'Belt'],
                ready: true,
              ),
              (
                family: BlouseFamily.sabyasachi,
                title: 'Sabyasachi',
                badges: const ['Bridal', 'Wide Belt'],
                ready: true,
              ),
            ]
            .where(
              (e) => search.isEmpty || e.title.toLowerCase().contains(search),
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: TmSpace.md),
      children: [
        // Opening + Cross Patti + Grain + Padded Cups controls
        Wrap(
          spacing: TmSpace.xs,
          runSpacing: TmSpace.xs,
          children: [
            ChoiceChip(
              label: const Text('Front Open (FO)'),
              selected: session.opening == BlouseOpening.frontOpen,
              onSelected: (_) =>
                  notifier.updateStyle(opening: BlouseOpening.frontOpen),
            ),
            ChoiceChip(
              label: const Text('Back Open (BO)'),
              selected: session.opening == BlouseOpening.backOpen,
              onSelected: (_) =>
                  notifier.updateStyle(opening: BlouseOpening.backOpen),
            ),
            FilterChip(
              label: const Text('Cross Patti (WP)'),
              selected: session.hasPatti,
              onSelected: (v) => notifier.updateStyle(hasPatti: v),
            ),
            FilterChip(
              label: const Text('45° Cross Cut'),
              selected: session.customization.cutGrain == GrainType.crossBias45,
              onSelected: (v) => notifier.updateCustomization(
                session.customization.copyWith(
                  cutGrain: v ? GrainType.crossBias45 : GrainType.straight,
                ),
              ),
            ),
            FilterChip(
              label: const Text('Padded Cups (+0.5")'),
              selected: session.customization.paddedCups,
              onSelected: (v) => notifier.updateCustomization(
                session.customization.copyWith(paddedCups: v),
              ),
            ),
          ],
        ),
        const SizedBox(height: TmSpace.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 780
                ? 4
                : (constraints.maxWidth >= 520 ? 3 : 2);
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                mainAxisSpacing: TmSpace.sm,
                crossAxisSpacing: TmSpace.sm,
                childAspectRatio: 0.96,
              ),
              itemBuilder: (context, idx) {
                final item = items[idx];
                return TmStyleCard(
                  title: item.title,
                  badges: item.badges,
                  isSelected: session.family == item.family,
                  disabled: !item.ready,
                  preview: CustomPaint(
                    size: const Size(110, 96),
                    painter: TechnicalSketchPainter(
                      side: SketchViewSide.front,
                      family: item.family,
                      opening: session.opening,
                      hasPatti: session.hasPatti,
                      sleeveStyle: session.sleeveStyle,
                      neckStyle: session.frontNeckStyle,
                      strokeColor: c.primary,
                    ),
                  ),
                  onTap: () => notifier.updateStyle(family: item.family),
                );
              },
            );
          },
        ),
        const SizedBox(height: TmSpace.md),
      ],
    );
  }
}

class _SleeveTab extends StatelessWidget {
  const _SleeveTab({
    required this.session,
    required this.search,
    required this.notifier,
  });

  final StudioSessionState session;
  final String search;
  final StudioSessionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final list = BasicSleeveStyle.values
        .where((s) => search.isEmpty || s.label.toLowerCase().contains(search))
        .toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 780
            ? 4
            : (constraints.maxWidth >= 520 ? 3 : 2);
        return GridView.builder(
          padding: const EdgeInsets.all(TmSpace.md),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: TmSpace.sm,
            crossAxisSpacing: TmSpace.sm,
            childAspectRatio: 0.96,
          ),
          itemBuilder: (context, i) {
            final s = list[i];
            return TmStyleCard(
              title: s.label,
              badges: [
                s.defaultLengthIn == null
                    ? 'Custom'
                    : '${s.defaultLengthIn!.toStringAsFixed(1)}"',
              ],
              isSelected: session.sleeveStyle == s,
              preview: CustomPaint(
                size: const Size(110, 96),
                painter: TechnicalSketchPainter(
                  side: SketchViewSide.front,
                  family: session.family,
                  opening: session.opening,
                  hasPatti: session.hasPatti,
                  sleeveStyle: s,
                  neckStyle: session.frontNeckStyle,
                  strokeColor: c.primary,
                  highlightSleeveOnly: true,
                ),
              ),
              onTap: () => notifier.updateStyle(sleeveStyle: s),
            );
          },
        );
      },
    );
  }
}

class _NeckTab extends StatelessWidget {
  const _NeckTab({
    required this.isFront,
    required this.session,
    required this.search,
    required this.notifier,
  });

  final bool isFront;
  final StudioSessionState session;
  final String search;
  final StudioSessionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final list = BasicNeckStyle.values
        .where((n) => search.isEmpty || n.label.toLowerCase().contains(search))
        .toList();
    final selected = isFront ? session.frontNeckStyle : session.backNeckStyle;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 780
            ? 4
            : (constraints.maxWidth >= 520 ? 3 : 2);
        return GridView.builder(
          padding: const EdgeInsets.all(TmSpace.md),
          itemCount: list.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: TmSpace.sm,
            crossAxisSpacing: TmSpace.sm,
            childAspectRatio: 0.96,
          ),
          itemBuilder: (context, i) {
            final n = list[i];
            return TmStyleCard(
              title: n.label,
              badges: [isFront ? 'Front' : 'Back'],
              isSelected: selected == n,
              preview: CustomPaint(
                size: const Size(110, 96),
                painter: TechnicalSketchPainter(
                  side: isFront ? SketchViewSide.front : SketchViewSide.back,
                  family: session.family,
                  opening: session.opening,
                  hasPatti: session.hasPatti,
                  sleeveStyle: session.sleeveStyle,
                  neckStyle: n,
                  strokeColor: c.primary,
                  highlightNeckOnly: true,
                ),
              ),
              onTap: () => isFront
                  ? notifier.updateStyle(frontNeckStyle: n)
                  : notifier.updateStyle(backNeckStyle: n),
            );
          },
        );
      },
    );
  }
}

class _FitPresetTab extends StatelessWidget {
  const _FitPresetTab({required this.session, required this.notifier});

  final StudioSessionState session;
  final StudioSessionNotifier notifier;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return ListView.separated(
      padding: const EdgeInsets.all(TmSpace.md),
      itemCount: FitPreset.all.length,
      separatorBuilder: (_, _) => const SizedBox(height: TmSpace.sm),
      itemBuilder: (context, i) {
        final p = FitPreset.all[i];
        final active = session.fitPreset.id == p.id;
        return Material(
          color: active ? c.selectedTint : c.surface,
          shape: RoundedRectangleBorder(
            borderRadius: TmRadius.cardAll,
            side: BorderSide(
              color: active ? c.borderStrong : c.borderSubtle,
              width: active ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: TmRadius.cardAll,
            onTap: () => notifier.updateStyle(fitPreset: p),
            child: Padding(
              padding: const EdgeInsets.all(TmSpace.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.label, style: context.tmText.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          p.description,
                          style: TextStyle(color: c.inkSecondary, fontSize: 13),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Bust +${p.bustEaseIn}" · Waist +${p.waistEaseIn}" · '
                          'Cap ease +${p.sleeveCapEaseIn}"',
                          style: tmMetricStyle(
                            color: c.accentText,
                            fontSize: 11.5,
                            mono: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (active) Icon(Icons.check_circle, color: c.success),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _LiveSplitSketch extends StatelessWidget {
  const _LiveSplitSketch({required this.session});

  final StudioSessionState session;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final swatch = FabricSwatchId.byName(session.previewSwatchId);
    final fill = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);

    return Padding(
      padding: const EdgeInsets.all(TmSpace.lg),
      child: Column(
        children: [
          Text('Live Technical Sketch', style: context.tmText.titleLarge),
          const SizedBox(height: TmSpace.md),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: TechnicalSketchPainter(
                                side: SketchViewSide.front,
                                family: session.family,
                                opening: session.opening,
                                hasPatti: session.hasPatti,
                                sleeveStyle: session.sleeveStyle,
                                neckStyle: session.frontNeckStyle,
                                strokeColor: c.primary,
                                fillColor: fill,
                                swatch: swatch,
                              ),
                            ),
                          ),
                          const Text('FRONT'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            child: CustomPaint(
                              size: Size.infinite,
                              painter: TechnicalSketchPainter(
                                side: SketchViewSide.back,
                                family: session.family,
                                opening: session.opening,
                                hasPatti: session.hasPatti,
                                sleeveStyle: session.sleeveStyle,
                                neckStyle: session.backNeckStyle,
                                strokeColor: c.primary,
                                fillColor: fill,
                                swatch: swatch,
                              ),
                            ),
                          ),
                          const Text('BACK'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: active ? c.primary : c.surfaceMuted,
        borderRadius: TmRadius.pillAll,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: active ? Colors.white : c.inkMuted,
        ),
      ),
    );
  }
}
