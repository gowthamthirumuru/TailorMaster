import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/widgets.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/database_providers.dart';
import '../../l10n/app_localizations.dart';
import '../studio/state/studio_session_provider.dart';

/// Saved drafts library with search, duplicate, rename, and undoable delete.
class DraftsLibraryScreen extends ConsumerStatefulWidget {
  const DraftsLibraryScreen({super.key});

  @override
  ConsumerState<DraftsLibraryScreen> createState() =>
      _DraftsLibraryScreenState();
}

class _DraftsLibraryScreenState extends ConsumerState<DraftsLibraryScreen> {
  String _query = '';

  Future<void> _renameDraft(PatternDraft draft) async {
    final ctrl = TextEditingController(text: draft.title);
    try {
      final ok = await showTmBottomSheet<bool>(
        context: context,
        title: 'Rename Draft',
        builder: (ctx) => Padding(
          padding: const EdgeInsets.all(TmSpace.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Draft Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: TmSpace.md),
              TmButton(
                label: 'Save Name',
                fullWidth: true,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
            ],
          ),
        ),
      );
      if (!mounted) return;
      if (ok == true && ctrl.text.trim().isNotEmpty) {
        await ref
            .read(tailorRepositoryProvider)
            .renameDraft(draft.id, ctrl.text);
      }
    } finally {
      ctrl.dispose();
    }
  }

  Future<void> _deleteDraft(PatternDraft draft) async {
    final repo = ref.read(tailorRepositoryProvider);
    final savedExports = await repo.getExportHistoryForDraft(draft.id);
    await repo.deleteDraft(draft.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${draft.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              await repo.restoreDraft(draft, exports: savedExports);
            } catch (_) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not restore draft. Please try again.'),
                  ),
                );
              }
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.tmColors;
    final draftsAsync = ref.watch(draftsStreamProvider(_query));

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navDrafts)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Padding(
            padding: EdgeInsets.all(context.horizontalPadding),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search drafts...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: TmSpace.md),
                Expanded(
                  child: draftsAsync.when(
                    data: (drafts) {
                      if (drafts.isEmpty) {
                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 360),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.folder_copy_outlined,
                                  size: 48,
                                  color: c.inkMuted,
                                ),
                                const SizedBox(height: TmSpace.sm),
                                Text(
                                  l10n.draftsEmptyTitle,
                                  style: context.tmText.titleLarge,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.draftsEmptyBody,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: c.inkSecondary),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final cols = responsiveGridColumns(
                            constraints.maxWidth,
                          );
                          if (cols <= 1) {
                            return ListView.separated(
                              itemCount: drafts.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: TmSpace.xs),
                              itemBuilder: (_, i) =>
                                  _buildDraftCard(context, drafts[i], c),
                            );
                          }
                          return GridView.builder(
                            itemCount: drafts.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: cols,
                                  mainAxisSpacing: TmSpace.sm,
                                  crossAxisSpacing: TmSpace.sm,
                                  mainAxisExtent: 84,
                                ),
                            itemBuilder: (_, i) =>
                                _buildDraftCard(context, drafts[i], c),
                          );
                        },
                      );
                    },
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (e, _) => Center(child: Text('Error: $e')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDraftCard(BuildContext context, PatternDraft d, TmColors c) {
    return Card(
      margin: EdgeInsets.zero,
      child: Center(
        child: ListTile(
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: c.selectedTint,
              borderRadius: TmRadius.inputAll,
            ),
            child: Icon(Icons.architecture_outlined, color: c.primary),
          ),
          title: Text(d.title, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text(
            '${d.templateId} · v${d.formulaVersion}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: c.inkSecondary),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (action) async {
              if (action == 'rename') {
                await _renameDraft(d);
              } else if (action == 'duplicate') {
                await ref.read(tailorRepositoryProvider).duplicateDraft(d);
              } else if (action == 'delete') {
                await _deleteDraft(d);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'rename', child: Text('Rename')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
          onTap: () {
            ref.read(studioSessionProvider.notifier).loadFromDraft(d);
            context.push('/studio/canvas');
          },
        ),
      ),
    );
  }
}
