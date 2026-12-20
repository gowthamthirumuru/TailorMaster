import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';

/// In-app tailoring reference guides & persisted Physical Muslin Fit-Validation
/// Protocol (`IMPLEMENTATION_PLAN.md` §7.2 + `TAILORING_RESEARCH_KNOWLEDGE_BASE.md`).
class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  static const String _prefsKey = 'tm_muslin_checklist_v1';
  static const List<int> _validationSizes = [30, 34, 38, 42, 46];
  static const List<({String key, String title, String detail})>
  _fitAuditItems = [
    (
      key: 'ruler_check',
      title: '1. Steel-ruler print verification (±0.5 mm)',
      detail:
          'Page 1 squares measure exact 2.0 in × 2.0 in (50.8 mm) and 5.0 cm × 5.0 cm.',
    ),
    (
      key: 'shoulder_sit',
      title: '2. Shoulders sit cleanly (no slip)',
      detail:
          'Shoulders stay planted even on deep 9"–10" back necks without sliding off.',
    ),
    (
      key: 'armhole_flat',
      title: '3. Armhole lies flat (no puffing/pinch)',
      detail:
          'Front armhole scoop sits smooth against the chest without wrinkles or tightness.',
    ),
    (
      key: 'apex_land',
      title: '4. Bust apex dart hits bust point (±0.5")',
      detail:
          'Main lower dart stops 0.75"–1.25" short of apex for a rounded, smooth cup.',
    ),
    (
      key: 'level_hem',
      title: '5. Waist hem stays level',
      detail:
          'Front hem does not ride up above the waist line during movement.',
    ),
    (
      key: 'sleeve_ease',
      title: '6. Smooth sleeve cap & full arm lift',
      detail:
          'Crown eases smoothly onto armhole with zero puckering; raising arms feels free.',
    ),
    (
      key: 'patti_match',
      title: '7. Cross Patti matches side seam',
      detail:
          'After closing the lower front dart, patti curve meets the side seam evenly.',
    ),
  ];

  Set<String> _checked = {};

  @override
  void initState() {
    super.initState();
    _loadChecklist();
  }

  Future<void> _loadChecklist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_prefsKey);
      if (saved != null && mounted) {
        setState(() => _checked = saved.toSet());
      }
    } catch (e) {
      debugPrint('TailorMaster: could not load checklist: $e');
    }
  }

  Future<void> _toggleCheck(String key) async {
    final next = Set<String>.from(_checked);
    if (!next.remove(key)) {
      next.add(key);
    }
    setState(() => _checked = next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsKey, next.toList());
    } catch (e) {
      debugPrint('TailorMaster: could not save checklist: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Help & Fit Validation'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Measure'),
              Tab(text: 'Tape PDF'),
              Tab(text: 'Muslin QA'),
            ],
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: TabBarView(
              children: [
                _buildMeasureTab(context),
                _buildTapePdfTab(context),
                _buildMuslinTab(context, c),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMeasureTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(TmSpace.md),
      children: const [
        TmBanner(
          tone: TmBannerTone.info,
          title: 'Body vs Stitched Blouse Mode',
          message:
              'Choose "Body" when measuring a person directly (TailorMaster adds wearing ease). Choose "Old Blouse" when copying a well-fitting stitched blouse (zero extra ease added!).',
        ),
        SizedBox(height: TmSpace.sm),
        _GuideCard(
          title: 'Before Measuring',
          body:
              '• Always wear the exact saree bra that will be worn with the blouse.\n'
              '• Keep the measuring tape parallel to the floor and snug (1 finger ease).\n'
              '• Never pull diagonally when measuring Upper Chest or Center Chest.',
        ),
        SizedBox(height: TmSpace.xs),
        _GuideCard(
          title: 'Key Blouse Measurements',
          body:
              '• Blouse Length: Highest shoulder point next to neck down to waist hem.\n'
              '• Upper Chest: Snug right under armpits above the bust.\n'
              '• Center Chest (Full Bust): Fullest horizontal point of the bust.\n'
              '• Front Dart Point: Highest shoulder point straight down to bust apex.\n'
              '• Full Shoulder: Bone-to-bone across the upper back (reduced automatically for deep backs).',
        ),
        SizedBox(height: TmSpace.xs),
        _GuideCard(
          title: 'Quick Fit Doctor',
          body:
              '• Shoulders slip off → Deep back neck needs 1.5"–2" shoulder reduction or add dori.\n'
              '• Armhole puffs in front → Increase front armhole scoop by 0.25"–0.5".\n'
              '• Tight across bust / gapes at hook → Increase center chest / use 45° bias cut.\n'
              '• Front rides up → Check heavy-bust cup delta (Center Chest − Upper Chest).',
        ),
      ],
    );
  }

  Widget _buildTapePdfTab(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(TmSpace.md),
      children: const [
        TmBanner(
          tone: TmBannerTone.warning,
          title: 'Always Print at 100% / Actual Size',
          message:
              'Disable "Fit to Page", "Shrink Oversized Pages", or "Scale to Fit". Use Settings → Print Calibration Ruler Only before printing a full draft.',
        ),
        SizedBox(height: TmSpace.sm),
        _GuideCard(
          title: 'Step-by-Step Assembly',
          body:
              '1. Verify BOTH Page 1 reference squares with a steel ruler (2.0 in × 2.0 in and 5.0 cm × 5.0 cm within ±0.5 mm).\n'
              '2. Follow the mini assembly grid map on Page 1 — blank gap sheets are already skipped to save paper.\n'
              '3. Trim along the dashed overlap guide rectangle (keep the corner "+" registration crosses visible).\n'
              '4. Match neighbor hints (e.g. RIGHT R1C2, BTM R2C1) so every "+" cross overlaps cleanly.\n'
              '5. Tape flat without tension before cutting out your brown-paper or lining pattern.',
        ),
        SizedBox(height: TmSpace.xs),
        _GuideCard(
          title: 'No Printer? Use Marking Guide',
          body:
              'Open Output #1 (Step-by-Step Marking Guide) from the Pattern Canvas to transfer exact measurements straight onto folded cloth using only a phone, tape, and chalk.',
        ),
      ],
    );
  }

  Widget _buildMuslinTab(BuildContext context, TmColors c) {
    final validKeys = <String>{
      for (final s in _validationSizes) 'size_$s',
      for (final item in _fitAuditItems) item.key,
    };
    final total = validKeys.length;
    final done = _checked.intersection(validKeys).length;

    return ListView(
      padding: const EdgeInsets.all(TmSpace.md),
      children: [
        const TmBanner(
          tone: TmBannerTone.info,
          title: 'Pre-Launch Physical Muslin Protocol',
          message:
              'Before cutting expensive silk or releasing publicly, test-stitch cheap cotton lining (asthar) across small, medium, and plus sizes below.',
        ),
        const SizedBox(height: TmSpace.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Validation Progress',
                        style: context.tmText.titleMedium,
                      ),
                    ),
                    const SizedBox(width: TmSpace.xs),
                    Text(
                      '$done / $total',
                      style: context.tmText.labelLarge?.copyWith(
                        fontFamily: 'JetBrainsMono',
                        color: c.accentText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: TmSpace.xs),
                ClipRRect(
                  borderRadius: TmRadius.pillAll,
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 7,
                    backgroundColor: c.surfaceMuted,
                    color: done == total ? c.success : c.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: TmSpace.sm),
        Text('Test Sizes (Cotton Asthar)', style: context.tmText.titleMedium),
        const SizedBox(height: TmSpace.xs),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.sm),
            child: Wrap(
              spacing: TmSpace.xs,
              runSpacing: TmSpace.xs,
              children: [
                for (final size in _validationSizes)
                  FilterChip(
                    label: Text('Size $size'),
                    selected: _checked.contains('size_$size'),
                    onSelected: (_) => _toggleCheck('size_$size'),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: TmSpace.sm),
        Text('Fit Audit Checklist', style: context.tmText.titleMedium),
        const SizedBox(height: TmSpace.xs),
        Card(
          child: Column(
            children: [
              for (var i = 0; i < _fitAuditItems.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                CheckboxListTile(
                  value: _checked.contains(_fitAuditItems[i].key),
                  onChanged: (_) => _toggleCheck(_fitAuditItems[i].key),
                  title: Text(_fitAuditItems[i].title),
                  subtitle: Text(
                    _fitAuditItems[i].detail,
                    style: TextStyle(color: c.inkSecondary, fontSize: 12.5),
                  ),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(TmSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: context.tmText.titleSmall?.copyWith(
                color: c.inkPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: TmSpace.xs),
            Text(
              body,
              style: context.tmText.bodyMedium?.copyWith(
                color: c.inkSecondary,
                height: 1.48,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
