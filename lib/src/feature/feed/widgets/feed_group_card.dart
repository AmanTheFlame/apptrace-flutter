import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_grouping.dart';

/// Collapsible card for a group of related feed rows.
class FeedGroupCard extends StatelessWidget {
  final FeedGroup group;
  final AppTracePalette palette;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;

  const FeedGroupCard({
    super.key,
    required this.group,
    required this.palette,
    required this.expanded,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CommonExpandableGroupCard(
      palette: palette,
      title: group.title,
      subtitle: group.subtitle,
      countLabel: '${group.items.length}',
      badgeText: group.badge,
      accentColor: group.isError ? palette.error : null,
      highlighted: group.isError,
      expanded: expanded,
      onToggle: onToggle,
      child: child,
    );
  }
}
