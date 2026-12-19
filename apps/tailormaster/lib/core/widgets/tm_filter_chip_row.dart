import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Horizontally scrollable pill filter chip row.
class TmFilterChipRow<T> extends StatelessWidget {
  const TmFilterChipRow({
    super.key,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelected,
    this.padding = const EdgeInsets.symmetric(horizontal: TmSpace.md),
  });

  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.tmColors;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: TmSpace.xs),
        itemBuilder: (context, index) {
          final item = items[index];
          final active = item == selected;
          return Material(
            color: active ? c.primary : c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: TmRadius.pillAll,
              side: BorderSide(color: active ? c.primary : c.borderSubtle),
            ),
            child: InkWell(
              borderRadius: TmRadius.pillAll,
              onTap: () => onSelected(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: TmSpace.md),
                child: Center(
                  child: Text(
                    labelOf(item),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white : c.inkSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
