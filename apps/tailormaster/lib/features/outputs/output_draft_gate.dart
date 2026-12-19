import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pattern_core/pattern_core.dart';

import '../../core/theme/tokens.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/database_providers.dart';
import '../studio/state/studio_session_provider.dart';

/// Loads a saved draft by [draftId] when it does not match the live studio session.
final savedOutputDraftProvider = FutureProvider.autoDispose
    .family<PatternDraft?, String>(
      (ref, draftId) => ref.watch(tailorRepositoryProvider).getDraft(draftId),
    );

/// Ensures every `/outputs/:draftId*` screen ALWAYS renders and exports the
/// **exact requested `draftId`** — never silently falling back to an unrelated
/// in-memory draft or corrupting `export_history`.
class OutputDraftGate extends ConsumerStatefulWidget {
  const OutputDraftGate({
    super.key,
    required this.draftId,
    required this.screenTitle,
    required this.builder,
  });

  final String draftId;
  final String screenTitle;
  final Widget Function(
    BuildContext context,
    PatternDocument document,
    String title,
  )
  builder;

  @override
  ConsumerState<OutputDraftGate> createState() => _OutputDraftGateState();
}

class _OutputDraftGateState extends ConsumerState<OutputDraftGate> {
  String? _hydratedDraftId;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(studioSessionProvider);
    if (session.draftId == widget.draftId) {
      final doc = ref.watch(computedPatternProvider);
      return widget.builder(context, doc, session.title);
    }

    final draftAsync = ref.watch(savedOutputDraftProvider(widget.draftId));
    return draftAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(widget.screenTitle)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(widget.screenTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 48,
                  color: context.tmColors.error,
                ),
                const SizedBox(height: TmSpace.sm),
                Text(
                  'Could not load pattern draft.',
                  style: context.tmText.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: TmSpace.xs),
                Text(
                  'Please return to your Drafts Library and try again.',
                  style: TextStyle(color: context.tmColors.inkSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
      data: (draft) {
        if (draft == null) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.screenTitle)),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(TmSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.search_off_rounded,
                      size: 48,
                      color: context.tmColors.inkMuted,
                    ),
                    const SizedBox(height: TmSpace.sm),
                    Text(
                      'Pattern draft not found',
                      style: context.tmText.titleLarge,
                    ),
                    const SizedBox(height: TmSpace.xs),
                    Text(
                      'This draft may have been deleted or belongs to a different backup.',
                      style: TextStyle(color: context.tmColors.inkSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Hydrate the active studio session cleanly post-frame so subsequent
        // steps (marking progress, unit switch, edits) target the right draft.
        if (_hydratedDraftId != draft.id) {
          _hydratedDraftId = draft.id;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            ref.read(studioSessionProvider.notifier).loadFromDraft(draft);
          });
        }
        return Scaffold(
          appBar: AppBar(title: Text(widget.screenTitle)),
          body: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
