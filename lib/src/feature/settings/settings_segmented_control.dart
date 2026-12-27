import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'settings_chip_row.dart';

/// Bordered segmented control: the selected segment is filled with primary.
class SettingsSegmentedControl<T> extends StatelessWidget {
  final AppTracePalette palette;
  final List<SettingsChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  const SettingsSegmentedControl({
    super.key,
    required this.palette,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final unselectedFill = p.isDark ? p.surfaceContainer : p.surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: p.outlineVariant),
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in options)
              InkWell(
                onTap: () => onSelected(option.value),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTraceTokens.gutterLg,
                    vertical: AppTraceTokens.gutterXs,
                  ),
                  color: option.value == selected ? p.primary : unselectedFill,
                  child: Text(
                    option.label,
                    style: AppTraceTokens.labelSm(
                      option.value == selected
                          ? p.onPrimary
                          : p.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
