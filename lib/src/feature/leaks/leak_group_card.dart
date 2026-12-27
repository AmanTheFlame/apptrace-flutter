import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'leak_report.dart';
import 'leak_report_row.dart';
import 'leaks_strings.dart';

/// Expandable card grouping leak reports that share a retained class name.
class LeakGroupCard extends StatelessWidget {
  final List<LeakReport> reports;
  final bool expanded;
  final AppTracePalette palette;
  final LeaksStrings strings;
  final VoidCallback onToggle;
  final void Function(LeakReport report) onCopy;

  const LeakGroupCard({
    super.key,
    required this.reports,
    required this.expanded,
    required this.palette,
    required this.strings,
    required this.onToggle,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final latest = reports.first;
    final rows = <Widget>[];
    for (var i = 0; i < reports.length; i++) {
      final report = reports[i];
      rows.add(
        LeakReportRow(
          report: report,
          palette: palette,
          strings: strings,
          onCopy: () => onCopy(report),
        ),
      );
      if (i < reports.length - 1) {
        rows.add(
          Divider(
            height: 1,
            thickness: 1,
            color: palette.outlineVariant.withValues(alpha: 0.5),
          ),
        );
      }
    }
    return CommonExpandableGroupCard(
      palette: palette,
      title: latest.simpleName,
      badgeText: strings.leakBadge,
      subtitle: '${latest.reason} • ${latest.heapUsedMb} MB',
      countLabel: '×${reports.length}',
      expanded: expanded,
      highlighted: true,
      accentColor: palette.error,
      onToggle: onToggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }
}
