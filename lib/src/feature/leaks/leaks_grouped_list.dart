import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'leak_report.dart';
import 'leak_report_row.dart';
import 'leak_group_card.dart';
import 'leaks_strings.dart';

/// Renders leaks, collapsing reports that share a class name into a group card
/// when grouping is enabled.
class LeaksGroupedList extends StatelessWidget {
  final ScrollController controller;
  final List<LeakReport> leaks;
  final AppTracePalette palette;
  final LeaksStrings strings;
  final Map<String, bool> expandedGroups;
  final void Function(String className, bool expanded) onToggleGroup;
  final void Function(LeakReport report) onCopy;

  const LeaksGroupedList({
    super.key,
    required this.controller,
    required this.leaks,
    required this.palette,
    required this.strings,
    required this.expandedGroups,
    required this.onToggleGroup,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<LeakReport>>{};
    for (final leak in leaks) {
      groups.putIfAbsent(leak.className, () => []).add(leak);
    }
    final entries = groups.entries.toList(growable: false);
    return ListView.builder(
      controller: controller,
      padding: EdgeInsets.zero,
      itemCount: entries.length,
      itemBuilder: (_, index) {
        final className = entries[index].key;
        final reports = entries[index].value;
        if (reports.length == 1) {
          return LeakReportRow(
            report: reports.first,
            palette: palette,
            strings: strings,
            onCopy: () => onCopy(reports.first),
          );
        }
        final expanded = expandedGroups[className] ?? false;
        return LeakGroupCard(
          reports: reports,
          expanded: expanded,
          palette: palette,
          strings: strings,
          onToggle: () => onToggleGroup(className, expanded),
          onCopy: onCopy,
        );
      },
    );
  }
}
