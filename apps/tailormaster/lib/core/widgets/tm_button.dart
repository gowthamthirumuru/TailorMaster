import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum TmButtonVariant { primary, secondary, ghost, danger }

/// Standard ≥48dp touch-target button matching TailorMaster design tokens.
class TmButton extends StatelessWidget {
  const TmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = TmButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final TmButtonVariant variant;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    final effectiveOnPressed = isLoading ? null : onPressed;

    final (bg, fg, border) = switch (variant) {
      TmButtonVariant.primary => (c.primary, Colors.white, Colors.transparent),
      TmButtonVariant.secondary => (c.surface, c.primary, c.borderStrong),
      TmButtonVariant.ghost => (
        Colors.transparent,
        c.primary,
        Colors.transparent,
      ),
      TmButtonVariant.danger => (c.error, Colors.white, Colors.transparent),
    };

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: TmSpace.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: 18),
          const SizedBox(width: TmSpace.xs),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: TmSpace.xs),
          Icon(trailingIcon, size: 18),
        ],
      ],
    );

    final isDisabled = effectiveOnPressed == null && !isLoading;
    final button = SizedBox(
      height: TmSpace.touchMin,
      width: fullWidth ? double.infinity : null,
      child: Material(
        color: isLoading
            ? (variant == TmButtonVariant.ghost
                  ? Colors.transparent
                  : (bg == Colors.transparent
                        ? c.surfaceMuted
                        : bg.withValues(alpha: 0.85)))
            : (isDisabled
                  ? (variant == TmButtonVariant.ghost
                        ? Colors.transparent
                        : c.surfaceMuted)
                  : bg),
        shape: RoundedRectangleBorder(
          borderRadius: TmRadius.inputAll,
          side: BorderSide(
            color: isDisabled ? c.borderSubtle : border,
            width: border == Colors.transparent ? 0 : 1.25,
          ),
        ),
        child: InkWell(
          borderRadius: TmRadius.inputAll,
          onTap: effectiveOnPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: TmSpace.md),
            child: IconTheme(
              data: IconThemeData(color: isDisabled ? c.inkMuted : fg),
              child: DefaultTextStyle.merge(
                style: TextStyle(color: isDisabled ? c.inkMuted : fg),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );

    return button;
  }
}
