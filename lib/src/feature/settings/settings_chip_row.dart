import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'settings_chip.dart';

/// One chip option for [SettingsChipRow].
class SettingsChipOption<T> {
  final T value;
  final String label;

  const SettingsChipOption({required this.value, required this.label});
}

/// Wraps chips into rows of [perRow] equal-width items.
class SettingsChipRow<T> extends StatelessWidget {
  final AppTracePalette palette;
  final List<SettingsChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final bool monospace;
  final int perRow;

  const SettingsChipRow({
    super.key,
    required this.palette,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.monospace = false,
    this.perRow = 5,
  });

  @override
  Widget build(BuildContext context) {
    final rows = <List<SettingsChipOption<T>>>[];
    for (var i = 0; i < options.length; i += perRow) {
      rows.add(options.sublist(i, (i + perRow).clamp(0, options.length)));
    }
    return Column(
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AppTraceTokens.gutterXs),
            child: Row(
              children: [
                for (final option in row)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTraceTokens.gutterXs / 2,
                      ),
                      child: SettingsChip(
                        palette: palette,
                        label: option.label,
                        selected: option.value == selected,
                        monospace: monospace,
                        onTap: () => onSelected(option.value),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
