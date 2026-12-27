import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'settings_group_toggle_row.dart';
import 'settings_strings.dart';

typedef SettingsUpdate = void Function(
  AppTraceSettings Function(AppTraceSettings current) transform,
);

class SettingsGroupingCard extends StatefulWidget {
  final AppTracePalette palette;
  final AppTraceSettings settings;
  final SettingsUpdate onUpdate;

  const SettingsGroupingCard({
    super.key,
    required this.palette,
    required this.settings,
    required this.onUpdate,
  });

  @override
  State<SettingsGroupingCard> createState() => _SettingsGroupingCardState();
}

class _SettingsGroupingCardState extends State<SettingsGroupingCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final strings = SettingsStrings.of(s.language);
    final items = <_GroupItem>[
      _GroupItem(
        title: strings.groupHttpTitle,
        subtitle: strings.groupHttpSubtitle,
        enabled: s.groupHttpItemsEnabled,
        apply: (c, v) => c.copyWith(groupHttpItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupEventsTitle,
        subtitle: strings.groupEventsSubtitle,
        enabled: s.groupEventItemsEnabled,
        apply: (c, v) => c.copyWith(groupEventItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupCrashesTitle,
        subtitle: strings.groupCrashesSubtitle,
        enabled: s.groupCrashItemsEnabled,
        apply: (c, v) => c.copyWith(groupCrashItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupAnrTitle,
        subtitle: strings.groupAnrSubtitle,
        enabled: s.groupAnrItemsEnabled,
        apply: (c, v) => c.copyWith(groupAnrItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupMockTitle,
        subtitle: strings.groupMockSubtitle,
        enabled: s.groupMockItemsEnabled,
        apply: (c, v) => c.copyWith(groupMockItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupLifecycleTitle,
        subtitle: strings.groupLifecycleSubtitle,
        enabled: s.groupLifecycleItemsEnabled,
        apply: (c, v) => c.copyWith(groupLifecycleItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupRecompositionTitle,
        subtitle: strings.groupRecompositionSubtitle,
        enabled: s.groupRecompositionItemsEnabled,
        apply: (c, v) => c.copyWith(groupRecompositionItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupLeaksTitle,
        subtitle: strings.groupLeaksSubtitle,
        enabled: s.groupLeaksItemsEnabled,
        apply: (c, v) => c.copyWith(groupLeaksItemsEnabled: v),
      ),
      _GroupItem(
        title: strings.groupLogcatTitle,
        subtitle: strings.groupLogcatSubtitle,
        enabled: s.groupLogcatItemsEnabled,
        apply: (c, v) => c.copyWith(groupLogcatItemsEnabled: v),
      ),
    ];
    final onCount = items.where((item) => item.enabled).length;

    return CommonExpandableGroupCard(
      palette: widget.palette,
      title: strings.groupingSection,
      subtitle: strings.groupingSubtitle,
      countLabel: strings.groupingCount(onCount, items.length),
      expanded: _expanded,
      onToggle: () => setState(() => _expanded = !_expanded),
      child: Column(
        children: [
          for (final item in items)
            SettingsGroupToggleRow(
              palette: widget.palette,
              title: item.title,
              subtitle: item.subtitle,
              value: item.enabled,
              onChanged: (v) => widget.onUpdate(
                (current) => item.apply(current, v),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupItem {
  final String title;
  final String subtitle;
  final bool enabled;
  final AppTraceSettings Function(AppTraceSettings, bool) apply;

  const _GroupItem({
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.apply,
  });
}
