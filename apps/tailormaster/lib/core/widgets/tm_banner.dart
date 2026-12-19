import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum TmBannerTone { info, success, warning, error }

/// Inline callout banner for validation warnings, print-at-100% notices, and tips.
class TmBanner extends StatelessWidget {
  const TmBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = TmBannerTone.info,
    this.icon,
  });

  final String message;
  final String? title;
  final TmBannerTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final (accent, bg, defaultIcon) = switch (tone) {
      TmBannerTone.info => (
        c.info,
        c.info.withValues(alpha: 0.08),
        Icons.info_outline,
      ),
      TmBannerTone.success => (
        c.success,
        c.success.withValues(alpha: 0.09),
        Icons.check_circle_outline,
      ),
      TmBannerTone.warning => (
        c.warning,
        c.warning.withValues(alpha: 0.10),
        Icons.warning_amber_rounded,
      ),
      TmBannerTone.error => (
        c.error,
        c.error.withValues(alpha: 0.08),
        Icons.error_outline,
      ),
    };

    return Container(
      padding: const EdgeInsets.all(TmSpace.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: TmRadius.inputAll,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, size: 18, color: accent),
          const SizedBox(width: TmSpace.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null) ...[
                  Text(
                    title!,
                    style: context.tmText.labelLarge?.copyWith(color: accent),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  message,
                  style: context.tmText.bodyMedium?.copyWith(
                    fontSize: 13,
                    color: c.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
