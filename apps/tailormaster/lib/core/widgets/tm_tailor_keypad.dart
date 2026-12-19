import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

/// Docked shop-floor numeric keypad with quick quarter-inch chips
/// (`.25`, `.50`, `.75`) and Prev/Next field traversal.
class TmTailorKeypad extends StatelessWidget {
  const TmTailorKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    required this.onQuickFraction,
    required this.onPrev,
    required this.onNext,
    required this.onDone,
    this.showFractions = true,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final ValueChanged<String> onQuickFraction;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;
  final VoidCallback onDone;
  final bool showFractions;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        TmSpace.sm,
        TmSpace.xs,
        TmSpace.sm,
        TmSpace.sm,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.borderSubtle)),
        boxShadow: TmElevation.modal,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (showFractions) ...[
                  for (final frac in const ['.25', '.50', '.75']) ...[
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _KeyChip(
                          label: frac,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onQuickFraction(frac);
                          },
                        ),
                      ),
                    ),
                  ],
                ] else
                  const Spacer(),
                const SizedBox(width: 4),
                TextButton(
                  onPressed: onDone,
                  child: Text(
                    'Done',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: TmSpace.xs),
            for (final row in const [
              ['1', '2', '3'],
              ['4', '5', '6'],
              ['7', '8', '9'],
              ['.', '0', '⌫'],
            ]) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    for (final key in row)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: _DigitKey(
                            label: key,
                            onTap: () {
                              HapticFeedback.selectionClick();
                              if (key == '⌫') {
                                onBackspace();
                              } else {
                                onDigit(key);
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: onPrev,
                    icon: const Icon(Icons.arrow_back_ios_new, size: 14),
                    label: const Text('Prev'),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward_ios, size: 14),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: c.accentSoft,
      borderRadius: TmRadius.inputAll,
      child: InkWell(
        borderRadius: TmRadius.inputAll,
        onTap: onTap,
        child: Container(
          height: 38,
          alignment: Alignment.center,
          child: Text(
            label,
            style: tmMetricStyle(color: c.accentText, fontSize: 14, mono: true),
          ),
        ),
      ),
    );
  }
}

class _DigitKey extends StatelessWidget {
  const _DigitKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return Material(
      color: c.surfaceMuted,
      borderRadius: TmRadius.inputAll,
      child: InkWell(
        borderRadius: TmRadius.inputAll,
        onTap: onTap,
        child: Container(
          height: 46,
          alignment: Alignment.center,
          child: Text(
            label,
            style: tmMetricStyle(
              color: c.inkPrimary,
              fontSize: 20,
              mono: label != '⌫',
            ),
          ),
        ),
      ),
    );
  }
}
