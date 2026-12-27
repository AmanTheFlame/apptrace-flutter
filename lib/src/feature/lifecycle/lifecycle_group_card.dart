import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_event_row.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_style.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:flutter/material.dart';

/// Expandable card for repeated transitions of the same component (grouping enabled).
class LifecycleGroupCard extends StatelessWidget {
  const LifecycleGroupCard({
    super.key,
    required this.entries,
    required this.isExpanded,
    required this.palette,
    required this.onToggleExpanded,
    required this.onEntryTap,
    required this.onEntryCopy,
  });

  final List<LifecycleEventEntry> entries;
  final bool isExpanded;
  final AppTracePalette palette;
  final VoidCallback onToggleExpanded;
  final ValueChanged<LifecycleEventEntry> onEntryTap;
  final ValueChanged<LifecycleEventEntry> onEntryCopy;

  @override
  Widget build(BuildContext context) {
    final latest = entries.first;
    return CommonExpandableGroupCard(
      palette: palette,
      title: latest.activityName,
      badgeText: latest.kindLabel,
      subtitle:
          'Latest: ${latest.event} • ${formatLifecycleTime(latest.timestampMillis)}',
      countLabel: '×${entries.length}',
      expanded: isExpanded,
      onToggle: onToggleExpanded,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            LifecycleEventRow(
              entry: entries[i],
              palette: palette,
              onTap: () => onEntryTap(entries[i]),
              onCopy: () => onEntryCopy(entries[i]),
            ),
            if (i < entries.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: palette.outlineVariant.withValues(alpha: 0.5),
              ),
          ],
        ],
      ),
    );
  }
}
