import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Horizontally scrolling row of selectable format pills (for example
/// Tree/Raw/Hex or the JSON/Text/Form selector). Mirrors Android
/// `CommonFormatPillRow`: 8dp spacing, 12h/6v padding, 12sp semibold labels,
/// and a primary fill on the selected pill.
class CommonFormatPillRow<T> extends StatelessWidget {
  final AppTracePalette palette;
  final List<T> items;
  final T selected;
  final String Function(T item) labelOf;
  final ValueChanged<T> onSelect;

  const CommonFormatPillRow({
    super.key,
    required this.palette,
    required this.items,
    required this.selected,
    required this.labelOf,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _Pill(
              label: labelOf(items[i]),
              selected: items[i] == selected,
              palette: p,
              onTap: () => onSelect(items[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool selected;
  final AppTracePalette palette;
  final VoidCallback onTap;

  const _Pill({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Material(
      color: selected ? p.primary : p.surfaceContainer,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(
            label,
            style: AppTraceTokens.labelMd(
              selected ? p.onPrimary : p.onSurfaceVariant,
            ).copyWith(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
