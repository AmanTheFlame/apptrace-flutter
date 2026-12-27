import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'compose_row.dart';
import 'compose_strings.dart';
import 'recomposition_tracker.dart';

class ComposeGroupCard extends StatelessWidget {
  final String groupTitle;
  final List<RecompositionEntry> entries;
  final bool expanded;
  final AppTracePalette palette;
  final VoidCallback onToggle;
  final ValueChanged<RecompositionEntry> onEntryTap;
  final ValueChanged<RecompositionEntry> onEntryCopy;
  final ComposeStrings strings;

  const ComposeGroupCard({
    super.key,
    required this.groupTitle,
    required this.entries,
    required this.expanded,
    required this.palette,
    required this.onToggle,
    required this.onEntryTap,
    required this.onEntryCopy,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final totalRecomps = entries.fold<int>(0, (sum, e) => sum + e.count);
    final hasUnstable = entries.any(
      (e) => e.stability == RecompositionStability.unstable,
    );
    return CommonExpandableGroupCard(
      palette: p,
      title: groupTitle,
      expanded: expanded,
      onToggle: onToggle,
      subtitle: strings.totalRecompositions(totalRecomps),
      countLabel: '${totalRecomps}x',
      badgeText: '${entries.length}',
      accentColor: hasUnstable ? p.error : p.primary,
      highlighted: hasUnstable,
      child: Column(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            ComposeRow(
              entry: entries[i],
              palette: p,
              onTap: () => onEntryTap(entries[i]),
              onCopy: () => onEntryCopy(entries[i]),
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
