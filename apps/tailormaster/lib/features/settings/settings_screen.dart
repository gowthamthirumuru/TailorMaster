import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pattern_core/pattern_core.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/state/app_settings_provider.dart';
import '../../core/state/auth_session_provider.dart';
import '../../core/state/shop_profile_provider.dart';
import '../../core/theme/studio_themes.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/export_helpers.dart';
import '../../core/widgets/widgets.dart';
import '../../data/repositories/backup_service.dart';
import '../../data/repositories/database_providers.dart';
import '../../l10n/app_localizations.dart';
import '../outputs/tiled_pdf/tiled_pdf_renderer.dart';
import '../studio/state/studio_session_provider.dart';

/// Complete persistent Settings & Boutique Configuration hub.
///
/// Every setting writes immediately to [SharedPreferences] so preferences
/// remain identical across app restarts and device reboots.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _backupBusy = false;

  Future<void> _exportBackup() async {
    setState(() => _backupBusy = true);
    try {
      final shareOrigin = shareOriginFor(context);
      final result = await ref.read(backupServiceProvider).exportZip();
      final ts = DateTime.now().toIso8601String().split('T').first;
      await SharePlus.instance.share(
        ShareParams(
          sharePositionOrigin: shareOrigin,
          files: [
            XFile.fromData(
              result.bytes,
              mimeType: 'application/zip',
              name: 'TailorMaster_Backup_$ts.zip',
            ),
          ],
          text:
              'TailorMaster backup (${result.summary.customers} customers, '
              '${result.summary.drafts} drafts).',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Backup failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _restoreBackup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Restore Local Backup?'),
        content: const Text(
          'Restoring a .zip backup replaces current customers, measurements, '
          'and drafts on this device. Corrupted files are rejected safely '
          'before touching existing data.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Choose .zip'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _backupBusy = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
        withData: true,
      );
      if (picked == null || picked.files.isEmpty) return;

      final file = picked.files.single;
      final bytes =
          file.bytes ??
          (file.path == null ? null : await File(file.path!).readAsBytes());
      if (bytes == null) {
        throw const BackupException('Could not read selected .zip file.');
      }

      final summary = await ref
          .read(backupServiceProvider)
          .restoreFromZip(bytes);
      if (!mounted) return;
      ref.invalidate(studioSessionProvider);
      ref.invalidate(recentDraftsProvider);
      ref.invalidate(draftsStreamProvider);
      ref.invalidate(customersStreamProvider);
      ref.invalidate(customerProfilesProvider);
      ref.invalidate(customerDraftsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Restored ${summary.customers} customers and '
            '${summary.drafts} drafts.',
          ),
        ),
      );
    } on BackupException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Restore failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _backupBusy = false);
    }
  }

  Future<void> _confirmSignOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'Your saved customers, drafts, shop profile, and settings will stay '
          'safely on this device. You can sign back in anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(authSessionProvider.notifier).signOut();
    }
  }

  Future<void> _confirmResetDefaults() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Preferences?'),
        content: const Text(
          'Resets units, margins, theme, and output toggles back to defaults. '
          'Customers, drafts, and your Shop Profile are NOT deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(appSettingsProvider.notifier).resetDefaults();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('App preferences reset to defaults.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final auth = ref.watch(authSessionProvider);
    final profile = ref.watch(shopProfileProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(TmSpace.md),
            children: [
              // 1. Account & Shop Profile
              Text('Account & Shop Profile', style: context.tmText.titleMedium),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: auth.isGuest
                    ? Padding(
                        padding: const EdgeInsets.all(TmSpace.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.person_outline_rounded,
                                  color: c.primary,
                                ),
                                const SizedBox(width: TmSpace.xs),
                                Expanded(
                                  child: Text(
                                    'Guest Mode',
                                    style: context.tmText.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Sign in or create a tailor account to add your Shop Name, Phone, and branded Order Cards.',
                              style: context.tmText.bodySmall?.copyWith(
                                color: c.inkSecondary,
                              ),
                            ),
                            const SizedBox(height: TmSpace.sm),
                            TmButton(
                              label: 'Sign In / Set Up Shop',
                              icon: Icons.login_rounded,
                              fullWidth: true,
                              onPressed: () =>
                                  ref.read(authSessionProvider.notifier).signOut(),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        children: [
                          ListTile(
                            leading: CircleAvatar(
                              backgroundColor: c.selectedTint,
                              child: Icon(
                                Icons.storefront_outlined,
                                color: c.primary,
                              ),
                            ),
                            title: Text(
                              profile.hasBranding
                                  ? profile.shopName
                                  : 'Your Boutique',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              [
                                if (profile.ownerName.isNotEmpty)
                                  profile.ownerName,
                                if (profile.city.isNotEmpty) profile.city,
                                if (auth.identifier != null) auth.identifier!,
                              ].join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: TextButton(
                              onPressed: () =>
                                  context.push('/settings/shop-profile'),
                              child: const Text('Edit'),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: Icon(Icons.logout_rounded, color: c.error),
                            title: Text(
                              'Sign Out / Switch Account',
                              style: TextStyle(color: c.error),
                            ),
                            onTap: _confirmSignOut,
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 2. Drafting & Measurement Defaults
              Text(
                'Drafting & Measurement Defaults',
                style: context.tmText.titleMedium,
              ),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TmSpace.md,
                        vertical: TmSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.settingsUnitLabel,
                            style: context.tmText.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Preview: ${formatWithDisplayFormat(inchToMm(10.25), settings.displayFormat)} '
                            '· ${settings.displayFormat.label}',
                            style: context.tmText.bodySmall?.copyWith(
                              color: c.inkSecondary,
                              fontFamily: 'JetBrainsMono',
                            ),
                          ),
                          const SizedBox(height: TmSpace.xs),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<MeasurementDisplayFormat>(
                              segments: const [
                                ButtonSegment(
                                  value: MeasurementDisplayFormat.inchesDecimal,
                                  label: Text('in'),
                                ),
                                ButtonSegment(
                                  value: MeasurementDisplayFormat.inchesFraction,
                                  label: Text('⅛" Tape'),
                                ),
                                ButtonSegment(
                                  value: MeasurementDisplayFormat.centimeters,
                                  label: Text('cm'),
                                ),
                              ],
                              selected: {settings.displayFormat},
                              onSelectionChanged: (s) =>
                                  notifier.setDisplayFormat(s.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: Text(l10n.settingsSideSeamLabel),
                      trailing: SegmentedButton<double>(
                        segments: const [
                          ButtonSegment(value: 1.5, label: Text('1.5"')),
                          ButtonSegment(value: 2.0, label: Text('2.0"')),
                        ],
                        selected: {settings.defaultSideSeamIn},
                        onSelectionChanged: (s) =>
                            notifier.setDefaultSideSeamIn(s.first),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Default Hook/Eye Allowance'),
                      trailing: SegmentedButton<double>(
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                        ),
                        segments: const [
                          ButtonSegment(value: 0.5, label: Text('½"')),
                          ButtonSegment(value: 0.75, label: Text('¾"')),
                          ButtonSegment(value: 1.0, label: Text('1"')),
                        ],
                        selected: {settings.defaultHookSeamIn},
                        onSelectionChanged: (s) =>
                            notifier.setDefaultHookSeamIn(s.first),
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TmSpace.md,
                        vertical: TmSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Default Fabric Roll Width',
                            style: context.tmText.titleSmall,
                          ),
                          const SizedBox(height: TmSpace.xs),
                          Wrap(
                            spacing: TmSpace.xs,
                            runSpacing: TmSpace.xs,
                            children: [
                              for (final w in const [
                                FabricRollWidth.cloth36In,
                                FabricRollWidth.cloth44In,
                                FabricRollWidth.cloth60In,
                              ])
                                ChoiceChip(
                                  label: Text(w.label),
                                  selected: settings.defaultRollWidth == w,
                                  onSelected: (_) =>
                                      notifier.setDefaultRollWidth(w),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 3. Output & Cutting Workflow
              Text(
                'Output & Cutting Workflow',
                style: context.tmText.titleMedium,
              ),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: TmSpace.md,
                        vertical: TmSpace.sm,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preferred Output Mode',
                            style: context.tmText.titleSmall,
                          ),
                          const SizedBox(height: TmSpace.xs),
                          Wrap(
                            spacing: TmSpace.xs,
                            runSpacing: TmSpace.xs,
                            children: [
                              for (final mode in PreferredCutMode.values)
                                ChoiceChip(
                                  label: Text(switch (mode) {
                                    PreferredCutMode.guide => 'Marking Guide',
                                    PreferredCutMode.pdfTiled => 'Tiled PDF',
                                    PreferredCutMode.plotter => 'Plotter',
                                    PreferredCutMode.projector => 'Projector',
                                  }),
                                  selected: settings.preferredCutMode == mode,
                                  onSelected: (_) =>
                                      notifier.setPreferredCutMode(mode),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Keep Screen Awake in Marking Guide'),
                      subtitle: const Text(
                        'Prevents phone sleep while chalking on cloth.',
                      ),
                      value: settings.keepScreenAwakeInMarking,
                      onChanged: notifier.setKeepScreenAwakeInMarking,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Include Calibration Ruler on PDFs'),
                      subtitle: const Text(
                        'Adds 2"×2" & 5×5 cm scale-check squares on Page 1.',
                      ),
                      value: settings.includeRulerOnPdf,
                      onChanged: notifier.setIncludeRulerOnPdf,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Show Shop Branding on Exports'),
                      subtitle: const Text(
                        'Prints Shop Name, Phone & Footer on Order Cards.',
                      ),
                      value: settings.showShopBrandingOnExports,
                      onChanged: notifier.setShowShopBrandingOnExports,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 4. Appearance & Studio Themes
              Text(
                l10n.settingsAppearanceSection,
                style: context.tmText.titleMedium,
              ),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(TmSpace.sm),
                  child: Wrap(
                    spacing: TmSpace.xs,
                    runSpacing: TmSpace.xs,
                    children: [
                      for (final theme in StudioThemeId.values)
                        _ThemeSwatchChip(
                          theme: theme,
                          selected: settings.themeId == theme,
                          onTap: () => notifier.setTheme(theme),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 5. Printer Calibration
              Text('Printer Calibration', style: context.tmText.titleMedium),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: ListTile(
                  leading: Icon(Icons.straighten_rounded, color: c.primary),
                  title: const Text('Print Calibration Ruler Only'),
                  subtitle: const Text(
                    '1-page A4 sheet with 2"×2", 5×5 cm squares & steel-ruler strip.',
                  ),
                  trailing: const Icon(Icons.print_outlined),
                  onTap: () async {
                    try {
                      await Printing.layoutPdf(
                        name: 'TailorMaster_Calibration_A4.pdf',
                        onLayout: (_) => generateCalibrationRulerPdf(),
                      );
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Could not open calibration print: $e',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 6. Data Backup & Restore
              Text('Data Backup & Restore', style: context.tmText.titleMedium),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.archive_outlined, color: c.primary),
                      title: const Text('Export Local Backup (.zip)'),
                      subtitle: const Text(
                        'Saves customers, profiles, drafts & history with CRC check.',
                      ),
                      trailing: _backupBusy
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.share_outlined),
                      onTap: _backupBusy ? null : _exportBackup,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(Icons.unarchive_outlined, color: c.primary),
                      title: const Text('Restore Backup (.zip)'),
                      subtitle: const Text(
                        'Validates checksum & restores atomically (rolls back on error).',
                      ),
                      trailing: const Icon(Icons.folder_open_outlined),
                      onTap: _backupBusy ? null : _restoreBackup,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 7. Help & Fit Validation
              Text('Help & Fit Validation', style: context.tmText.titleMedium),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: ListTile(
                  leading: Icon(Icons.menu_book_outlined, color: c.primary),
                  title: const Text('Guides & Muslin Fit Checklist'),
                  subtitle: const Text(
                    'How to measure, how to tape PDFs & sizes 30–46 muslin QA.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/guides'),
                ),
              ),
              const SizedBox(height: TmSpace.lg),

              // 8. Reset Preferences
              TmButton(
                label: 'Reset Preferences to Defaults',
                variant: TmButtonVariant.secondary,
                icon: Icons.restart_alt_rounded,
                fullWidth: true,
                onPressed: _confirmResetDefaults,
              ),
              const SizedBox(height: TmSpace.lg),

              // 9. About
              Text(
                l10n.settingsAboutSection,
                style: context.tmText.titleMedium,
              ),
              const SizedBox(height: TmSpace.xs),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: Text(l10n.appTitle),
                      subtitle: Text(
                        l10n.appTagline,
                        style: TextStyle(color: c.inkSecondary),
                      ),
                      trailing: Text(
                        '${l10n.settingsVersionLabel} 1.0.0',
                        style: tmMetricStyle(
                          color: c.inkMuted,
                          fontSize: 12,
                          mono: true,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Icon(
                        Icons.privacy_tip_outlined,
                        size: 20,
                        color: c.success,
                      ),
                      title: const Text('Offline-First Privacy'),
                      subtitle: Text(
                        'All customer records, settings, and shop profiles persist '
                        'locally on this device across restarts and reboots.',
                        style: TextStyle(color: c.inkSecondary, fontSize: 12.5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: TmSpace.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeSwatchChip extends StatelessWidget {
  const _ThemeSwatchChip({
    required this.theme,
    required this.selected,
    required this.onTap,
  });

  final StudioThemeId theme;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: selected ? c.selectedTint : c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.pillAll,
        side: BorderSide(
          color: selected ? theme.primary : c.borderSubtle,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: TmRadius.pillAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TmSpace.sm,
            vertical: TmSpace.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: theme.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 3),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: theme.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: TmSpace.xs),
              Text(
                theme.label,
                style: context.tmText.labelMedium?.copyWith(
                  color: c.inkPrimary,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
