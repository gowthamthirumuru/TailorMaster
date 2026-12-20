import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Shows a rounded 24dp modal bottom sheet with drag handle.
Future<T?> showTmBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  String? title,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 640),
    backgroundColor: context.tmColors.surface,
    shape: RoundedRectangleBorder(borderRadius: TmRadius.sheetTop),
    builder: (ctx) => SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: TmSpace.xs),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: ctx.tmColors.borderSubtle,
                borderRadius: TmRadius.pillAll,
              ),
            ),
            if (title != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  TmSpace.md,
                  TmSpace.sm,
                  TmSpace.md,
                  TmSpace.xs,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: ctx.tmText.titleLarge)),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
            ],
            Flexible(child: SingleChildScrollView(child: builder(ctx))),
          ],
        ),
      ),
    ),
  );
}
