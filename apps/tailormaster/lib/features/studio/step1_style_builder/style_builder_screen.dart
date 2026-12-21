import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/state/app_settings_provider.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/widgets.dart';
import '../catalog_visuals/catalog_visual_card.dart';
import '../catalog_visuals/composite_blouse_preview.dart';
import '../state/studio_session_provider.dart';

enum _StyleTab { body, sleeve, frontNeck, backNeck, collar, backDrop, patch, fit }

enum _BodyGroup {
  all('All'),
  favorites('♥ Favs'),
  classic('Classic'),
  princess('Princess'),
  katori('Katori'),
  designer('Designer'),
  signature('★ Sig');

  const _BodyGroup(this.label);
  final String label;
}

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
  _BodyGroup _bodyGroup = _BodyGroup.all;
  CompositePaneSelection _viewMode = CompositePaneSelection.both;
  String _search = '';
  Set<String> _favoriteFamilies = <String>{};

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(sharedPreferencesProvider)
        ?.getStringList('tm_favorite_families');
    if (saved != null) {
      _favoriteFamilies = saved.toSet();
    }
  }

  Future<void> _toggleFavorite(BlouseFamily family) async {
    setState(() {
      if (_favoriteFamilies.contains(family.name)) {
        _favoriteFamilies.remove(family.name);
      } else {
        _favoriteFamilies.add(family.name);
      }
    });
    await ref
        .read(sharedPreferencesProvider)
        ?.setStringList('tm_favorite_families', _favoriteFamilies.toList());
  }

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
        if (!split)
          CompositeBlousePreview(
            session: session,
            viewMode: _viewMode,
            compact: true,
            onViewModeChanged: (m) => setState(() => _viewMode = m),
            onColorChanged: notifier.setPreviewColor,
            onExpandTap: () => context.push('/studio/preview'),
          ),
        const SizedBox(height: TmSpace.xs),
        TmFilterChipRow<_StyleTab>(
          items: _StyleTab.values,
          selected: _tab,
          labelOf: (t) => switch (t) {
            _StyleTab.body => 'Body (${BlouseFamily.values.length})',
            _StyleTab.sleeve => 'Sleeve (${BasicSleeveStyle.values.length})',
            _StyleTab.frontNeck => 'Front Neck',
            _StyleTab.backNeck => 'Back Neck',
            _StyleTab.collar => 'Collar (${CollarStyle.values.length - 1})',
            _StyleTab.backDrop => 'Back Drop (${BackDropStyle.values.length - 1})',
            _StyleTab.patch => 'Patch (${PatchStyle.values.length - 1})',
            _StyleTab.fit => 'Fit Preset',
          },
          onSelected: (t) => setState(() {
            _tab = t;
            _search = '';
            if (t == _StyleTab.backNeck || t == _StyleTab.backDrop) {
              _viewMode = CompositePaneSelection.back;
            } else if (t == _StyleTab.frontNeck || t == _StyleTab.collar) {
              _viewMode = CompositePaneSelection.front;
            }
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
        if (_tab == _StyleTab.body && session.family == BlouseFamily.sabyasachi)
          Padding(
            padding: const EdgeInsets.fromLTRB(TmSpace.md, TmSpace.xs, TmSpace.md, 0),
            child: ActionChip(
              avatar: Icon(Icons.auto_awesome_rounded, size: 16, color: c.accentText),
              label: const Text('Apply Sabyasachi Pairing: Plunge V + Wide Belt'),
              onPressed: () => notifier.updateStyle(
                frontNeckStyle: BasicNeckStyle.plungeV,
                backNeckStyle: BasicNeckStyle.plungeV,
                hasPatti: true,
              ),
            ),
          ),
        if (_tab == _StyleTab.body && session.family == BlouseFamily.corsetBustier)
          Padding(
            padding: const EdgeInsets.fromLTRB(TmSpace.md, TmSpace.xs, TmSpace.md, 0),
            child: ActionChip(
              avatar: Icon(Icons.auto_awesome_rounded, size: 16, color: c.accentText),
              label: const Text('Apply Corset Pairing: Sweetheart + Padded Cups'),
              onPressed: () {
                notifier.updateStyle(frontNeckStyle: BasicNeckStyle.sweetheart);
                notifier.updateCustomization(
                  session.customization.copyWith(paddedCups: true),
                );
              },
            ),
          ),
        const SizedBox(height: TmSpace.sm),
        Expanded(
          child: switch (_tab) {
            _StyleTab.body => _BodyTab(
              session: session,
              search: _search,
              group: _bodyGroup,
              favorites: _favoriteFamilies,
              onGroupChanged: (g) => setState(() => _bodyGroup = g),
              onToggleFavorite: _toggleFavorite,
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
            _StyleTab.collar => _VisualEnumGridTab<CollarStyle>(
              items: CollarStyle.values,
              selected: session.collarStyle,
              labelOf: (e) => e.label,
              badgeOf: (e) => e == CollarStyle.none
                  ? 'Default'
                  : CatalogCompatibility.isCollarCompatible(session.family, e)
                  ? 'Compatible'
                  : 'Check Fit',
              previewOf: (e) => CatalogVisualPreview.collar(
                collarStyle: e,
                baseColor: session.previewColorValue == null
                    ? null
                    : Color(session.previewColorValue!),
              ),
              search: _search,
              onSelect: (e) => notifier.updateStyle(collarStyle: e),
            ),
            _StyleTab.backDrop => _VisualEnumGridTab<BackDropStyle>(
              items: BackDropStyle.values,
              selected: session.backDropStyle,
              labelOf: (e) => e.label,
              badgeOf: (e) => e.label.startsWith('★')
                  ? 'Signature'
                  : (e == BackDropStyle.none ? 'Default' : 'Back'),
              previewOf: (e) => CatalogVisualPreview.backDrop(
                backDropStyle: e,
                baseColor: session.previewColorValue == null
                    ? null
                    : Color(session.previewColorValue!),
              ),
              search: _search,
              onSelect: (e) => notifier.updateStyle(backDropStyle: e),
            ),
            _StyleTab.patch => _VisualEnumGridTab<PatchStyle>(
              items: PatchStyle.values,
              selected: session.patchStyle,
              labelOf: (e) => e.label,
              badgeOf: (e) => e.label.startsWith('★')
                  ? 'Signature'
                  : (e == PatchStyle.none ? 'Default' : 'Template'),
              previewOf: (e) => CatalogVisualPreview.patch(
                patchStyle: e,
                baseColor: session.previewColorValue == null
                    ? null
                    : Color(session.previewColorValue!),
              ),
              search: _search,
              onSelect: (e) => notifier.updateStyle(patchStyle: e),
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
                Expanded(
                  child: CompositeBlousePreview(
                    session: session,
                    viewMode: _viewMode,
                    compact: false,
                    onViewModeChanged: (m) => setState(() => _viewMode = m),
                    onColorChanged: notifier.setPreviewColor,
                    onExpandTap: () => context.push('/studio/preview'),
                  ),
                ),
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
    required this.group,
    required this.favorites,
    required this.onGroupChanged,
    required this.onToggleFavorite,
    required this.notifier,
  });

  final StudioSessionState session;
  final String search;
  final _BodyGroup group;
  final Set<String> favorites;
  final ValueChanged<_BodyGroup> onGroupChanged;
  final ValueChanged<BlouseFamily> onToggleFavorite;
  final StudioSessionNotifier notifier;

  bool _matchesGroup(BlouseFamily f) {
    final name = f.name.toLowerCase();
    return switch (group) {
      _BodyGroup.all => true,
      _BodyGroup.favorites => favorites.contains(f.name),
      _BodyGroup.classic =>
        name.contains('dart') ||
            name.contains('madrasi') ||
            name.contains('kerala'),
      _BodyGroup.princess =>
        name.contains('princess') || name.contains('padded'),
      _BodyGroup.katori => name.contains('katori'),
      _BodyGroup.designer =>
        name.contains('corset') ||
            name.contains('peplum') ||
            name.contains('jacket') ||
            name.contains('angrakha') ||
            name.contains('halter') ||
            name.contains('bardot') ||
            name.contains('shoulder') ||
            name.contains('tube') ||
            name.contains('tie') ||
            name.contains('sabyasachi'),
      _BodyGroup.signature => f.label.startsWith('★'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tint = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);
    final items = BlouseFamily.values
        .where(_matchesGroup)
        .map(
          (f) => (
            family: f,
            title: f.label,
            badges: [
              if (f.label.startsWith('★')) 'Signature',
              if (CatalogCompatibility.disablesSetInSleeves(f)) 'Sleeveless',
              if (CatalogCompatibility.isSingleSleeveOnly(f)) '1-Side',
              if (CatalogCompatibility.requiresIntegratedBelt(f)) 'Belt',
              if (!CatalogCompatibility.requiresIntegratedBelt(f) &&
                  !CatalogCompatibility.disablesSetInSleeves(f) &&
                  !CatalogCompatibility.isSingleSleeveOnly(f))
                session.opening.code,
            ],
            ready: true,
          ),
        )
        .where(
          (e) => search.isEmpty || e.title.toLowerCase().contains(search),
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: TmSpace.md),
      children: [
        // Sub-group quick filter strip
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final g in _BodyGroup.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(
                      g == _BodyGroup.favorites && favorites.isNotEmpty
                          ? '${g.label} (${favorites.length})'
                          : g.label,
                    ),
                    selected: group == g,
                    onSelected: (_) => onGroupChanged(g),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: TmSpace.xs),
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
                final isFav = favorites.contains(item.family.name);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: TmStyleCard(
                        title: item.title,
                        badges: item.badges,
                        isSelected: session.family == item.family,
                        disabled: !item.ready,
                        preview: CatalogVisualPreview.body(
                          family: item.family,
                          opening: session.opening,
                          hasPatti: session.hasPatti,
                          baseColor: tint,
                        ),
                        onTap: () => notifier.updateStyle(family: item.family),
                      ),
                    ),
                    Positioned(
                      top: 6,
                      left: 6,
                      child: InkResponse(
                        radius: 16,
                        onTap: () => onToggleFavorite(item.family),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Icon(
                            isFav
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            size: 15,
                            color: isFav
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ),
                  ],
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
    final tint = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);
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
              preview: CatalogVisualPreview.sleeve(
                sleeveStyle: s,
                baseColor: tint,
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
    final tint = session.previewColorValue == null
        ? null
        : Color(session.previewColorValue!);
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
              preview: CatalogVisualPreview.neck(
                neckStyle: n,
                isFrontNeck: isFront,
                baseColor: tint,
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

class _VisualEnumGridTab<T> extends StatelessWidget {
  const _VisualEnumGridTab({
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.badgeOf,
    required this.previewOf,
    required this.search,
    required this.onSelect,
  });

  final List<T> items;
  final T selected;
  final String Function(T) labelOf;
  final String Function(T) badgeOf;
  final Widget Function(T) previewOf;
  final String search;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final filtered = items
        .where(
          (e) =>
              search.isEmpty || labelOf(e).toLowerCase().contains(search),
        )
        .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 780
            ? 4
            : (constraints.maxWidth >= 520 ? 3 : 2);
        return GridView.builder(
          padding: const EdgeInsets.all(TmSpace.md),
          itemCount: filtered.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            mainAxisSpacing: TmSpace.sm,
            crossAxisSpacing: TmSpace.sm,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, i) {
            final item = filtered[i];
            return TmStyleCard(
              title: labelOf(item),
              badges: [badgeOf(item)],
              isSelected: item == selected,
              preview: previewOf(item),
              onTap: () => onSelect(item),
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


