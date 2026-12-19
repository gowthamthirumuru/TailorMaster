import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum TmFitStatus { optimal, warning, mismatch }

/// Compact status pill surfaced on the Pattern Canvas (e.g., armhole vs sleeve cap).
class TmFitBadge extends StatelessWidget {
  const TmFitBadge({
    super.key,
    required this.label,
    required this.status,
    this.onTap,
  });

  final String label;
  final TmFitStatus status;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final (color, icon) = switch (status) {
      TmFitStatus.optimal => (c.success, Icons.verified_outlined),
      TmFitStatus.warning => (c.warning, Icons.warning_amber_rounded),
      TmFitStatus.mismatch => (c.error, Icons.error_outline),
    };

    return Material(
      color: color.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: TmRadius.pillAll,
        side: BorderSide(color: color.withValues(alpha: 0.35)),
      ),
      child: InkWell(
        borderRadius: TmRadius.pillAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TmSpace.sm,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: tmMetricStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
