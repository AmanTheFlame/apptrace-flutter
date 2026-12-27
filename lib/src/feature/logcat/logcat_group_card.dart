import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'logcat_entry.dart';
import 'logcat_row.dart';
import 'logcat_strings.dart';

/// Expandable card for a tag group when Logcat grouping is enabled. Port of
/// Android `LogcatGroupCard`.
class LogcatGroupCard extends StatelessWidget {
  final String tag;
  final List<LogcatEntry> entries;
  final bool expanded;
  final int? expandedEntryId;
  final AppTracePalette palette;
  final LogcatStrings strings;
  final VoidCallback onToggleGroup;
  final ValueChanged<int> onToggleEntry;
  final ValueChanged<LogcatEntry> onCopy;

  const LogcatGroupCard({
    super.key,
    required this.tag,
    required this.entries,
    required this.expanded,
    required this.expandedEntryId,
    required this.palette,
    required this.strings,
    required this.onToggleGroup,
    required this.onToggleEntry,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final latest = entries.first;
    final hasError = entries.any(
      (entry) => entry.level == 'E' || entry.level == 'A' || entry.level == 'F',
    );
    return CommonExpandableGroupCard(
      palette: p,
      title: tag,
      expanded: expanded,
      onToggle: onToggleGroup,
      subtitle: latest.message,
      countLabel: '×${entries.length}',
      badgeText: latest.level,
      accentColor: hasError ? p.error : p.primary,
      highlighted: hasError,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            LogcatRow(
              entry: entries[i],
              expanded: entries[i].id == expandedEntryId,
              palette: p,
              strings: strings,
              onToggleExpand: () => onToggleEntry(entries[i].id),
              onCopy: () => onCopy(entries[i]),
            ),
            if (i < entries.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: p.outlineVariant.withValues(alpha: 0.5),
              ),
          ],
        ],
      ),
    );
  }
}
