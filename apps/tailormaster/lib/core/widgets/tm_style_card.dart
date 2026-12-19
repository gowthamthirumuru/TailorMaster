import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Selectable catalog card for garments, blouse bases, sleeves, and necks.
class TmStyleCard extends StatelessWidget {
  const TmStyleCard({
    super.key,
    required this.title,
    required this.preview,
    this.badges = const [],
    this.isSelected = false,
    this.disabled = false,
    this.onTap,
  });

  final String title;
  final Widget preview;
  final List<String> badges;
  final bool isSelected;
  final bool disabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    return Opacity(
      opacity: disabled ? 0.52 : 1.0,
      child: Material(
        color: isSelected ? c.selectedTint : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: TmRadius.cardAll,
          side: BorderSide(
            color: isSelected ? c.borderStrong : c.borderSubtle,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: TmRadius.cardAll,
          onTap: disabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(TmSpace.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Center(child: preview),
                      if (isSelected)
                        Positioned(
                          top: 0,
                          right: 0,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: c.success,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: TmSpace.xs),
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.tmText.titleMedium?.copyWith(fontSize: 13),
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final badge in badges)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceMuted,
                            borderRadius: TmRadius.pillAll,
                          ),
                          child: Text(
                            badge,
                            style: context.tmText.labelSmall?.copyWith(
                              color: c.inkSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
