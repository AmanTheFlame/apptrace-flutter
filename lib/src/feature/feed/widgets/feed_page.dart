import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_grouping.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_group_card.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';

/// One feed page: shimmer while loading, empty state, or the grouped list.
class FeedPage extends StatelessWidget {
  final List<FeedGroup> groups;
  final Set<String> expandedGroupKeys;
  final ValueChanged<String> onToggleGroup;
  final Widget Function(UnifiedFeedItem item) rowBuilder;
  final ScrollController controller;
  final AppTracePalette palette;
  final AppTraceStrings strings;
  final bool isLoading;
  final bool isSearching;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry groupPadding;

  const FeedPage({
    super.key,
    required this.groups,
    required this.expandedGroupKeys,
    required this.onToggleGroup,
    required this.rowBuilder,
    required this.controller,
    required this.palette,
    required this.strings,
    required this.isLoading,
    required this.isSearching,
    required this.padding,
    this.groupPadding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      if (isLoading) return CommonFeedListShimmer(palette: palette);
      return CommonEmptyState(
        icon: Icons.swap_vert_rounded,
        title: strings.noMatchingActions,
        subtitle: isSearching
            ? strings.feedEmptySearchHint
            : strings.feedEmptyDefaultHint,
        palette: palette,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      );
    }
    return ListView.builder(
      controller: controller,
      padding: padding,
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        if (group.items.isEmpty) return const SizedBox.shrink();
        if (!group.isGrouped) return rowBuilder(group.items.first);
        return Padding(
          key: ValueKey('${group.key}_$index'),
          padding: groupPadding,
          child: FeedGroupCard(
            group: group,
            palette: palette,
            expanded: expandedGroupKeys.contains(group.key),
            onToggle: () => onToggleGroup(group.key),
            child: Column(
              children: [for (final item in group.items) rowBuilder(item)],
            ),
          ),
        );
      },
    );
  }
}
