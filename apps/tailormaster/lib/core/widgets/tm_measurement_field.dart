import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum TmFieldStatus { normal, warning, error }

/// Unclipped measurement field displaying full decimal values up to `999.99`
/// with unit badge and tabular figures.
class TmMeasurementField extends StatelessWidget {
  const TmMeasurementField({
    super.key,
    required this.label,
    required this.valueText,
    required this.unitLabel,
    this.isFocused = false,
    this.readOnly = false,
    this.status = TmFieldStatus.normal,
    this.onTap,
    this.onInfoTap,
  });

  final String label;
  final String valueText;
  final String unitLabel;
  final bool isFocused;
  final bool readOnly;
  final TmFieldStatus status;
  final VoidCallback? onTap;
  final VoidCallback? onInfoTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    final borderColor = switch ((status, isFocused)) {
      (TmFieldStatus.error, _) => c.error,
      (TmFieldStatus.warning, _) => c.warning,
      (_, true) => c.borderStrong,
      _ => c.borderSubtle,
    };

    final bgColor = readOnly
        ? c.surfaceMuted
        : isFocused
        ? c.selectedTint
        : c.surface;

    return Semantics(
      label: '$label, $valueText $unitLabel',
      button: !readOnly,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: TmRadius.inputAll,
          side: BorderSide(color: borderColor, width: isFocused ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: TmRadius.inputAll,
          onTap: readOnly ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TmSpace.sm,
              vertical: TmSpace.xs + 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tmText.labelMedium?.copyWith(
                          color: readOnly ? c.inkMuted : c.inkSecondary,
                        ),
                      ),
                    ),
                    if (onInfoTap != null)
                      GestureDetector(
                        onTap: onInfoTap,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.help_outline,
                            size: 15,
                            color: c.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          valueText.isEmpty ? '—' : valueText,
                          maxLines: 1,
                          softWrap: false,
                          style: tmMetricStyle(
                            color: readOnly ? c.inkSecondary : c.inkPrimary,
                            fontSize: 18,
                            mono: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unitLabel,
                      style: context.tmText.labelMedium?.copyWith(
                        color: c.inkMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
