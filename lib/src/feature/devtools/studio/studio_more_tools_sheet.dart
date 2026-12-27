import 'package:flutter/material.dart';

import '../../../core/common/l10n/apptrace_strings.dart';
import '../../../core/ui/theme/apptrace_theme.dart';
import '../../../core/ui/widgets/common_bottom_sheet.dart';
import '../devtools_strings.dart';
import 'studio_labels.dart';
import 'studio_more_tool_row.dart';
import 'studio_tab.dart';

/// Shows the Device Studio "More" sheet and resolves to the chosen overflow tab.
Future<StudioTab?> showStudioMoreToolsSheet({
  required BuildContext context,
  required List<StudioTab> tabs,
  required StudioTab? selected,
  required StudioLabels labels,
  required DevtoolsStrings devtoolsStrings,
  required AppTracePalette palette,
  AppTraceStrings? strings,
}) {
  return showModalBottomSheet<StudioTab>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => StudioMoreToolsSheet(
      tabs: tabs,
      selected: selected,
      labels: labels,
      devtoolsStrings: devtoolsStrings,
      palette: palette,
      strings: strings,
      onSelect: (tab) => Navigator.of(sheetContext).pop(tab),
    ),
  );
}

/// Overflow tool list for Device Studio, mirroring Android `StudioMoreToolsSheet`.
class StudioMoreToolsSheet extends StatelessWidget {
  final List<StudioTab> tabs;
  final StudioTab? selected;
  final StudioLabels labels;
  final DevtoolsStrings devtoolsStrings;
  final AppTracePalette palette;
  final AppTraceStrings? strings;
  final ValueChanged<StudioTab> onSelect;

  const StudioMoreToolsSheet({
    super.key,
    required this.tabs,
    required this.selected,
    required this.labels,
    required this.devtoolsStrings,
    required this.palette,
    required this.onSelect,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    return CommonBottomSheet(
      title: labels.more,
      palette: palette,
      strings: strings,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tab in tabs) ...[
            StudioMoreToolRow(
              label: tab.label(labels),
              description: tab.description(devtoolsStrings),
              icon: tab.icon,
              selected: tab == selected,
              palette: palette,
              onTap: () => onSelect(tab),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }
}
