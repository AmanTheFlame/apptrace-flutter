import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'settings_group_toggle_row.dart';
import 'settings_labels.dart';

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
    final items = <_GroupItem>[
      _GroupItem(
        title: 'API Endpoints (HTTP)',
        subtitle: 'Combine calls with the same method and path',
        enabled: s.groupHttpItemsEnabled,
        apply: (c, v) => c.copyWith(groupHttpItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Events',
        subtitle: 'Combine events with the same name and source',
        enabled: s.groupEventItemsEnabled,
        apply: (c, v) => c.copyWith(groupEventItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Crashes',
        subtitle: 'Combine crashes with the same exception title',
        enabled: s.groupCrashItemsEnabled,
        apply: (c, v) => c.copyWith(groupCrashItemsEnabled: v),
      ),
      _GroupItem(
        title: 'ANRs',
        subtitle: 'Combine ANR reports with the same title',
        enabled: s.groupAnrItemsEnabled,
        apply: (c, v) => c.copyWith(groupAnrItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Mock Rules',
        subtitle: 'Combine mock rules for the same endpoint path (on by default)',
        enabled: s.groupMockItemsEnabled,
        apply: (c, v) => c.copyWith(groupMockItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Lifecycle Screens',
        subtitle:
            'Combine transitions for the same Activity, Fragment, or Compose screen',
        enabled: s.groupLifecycleItemsEnabled,
        apply: (c, v) => c.copyWith(groupLifecycleItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Compose Recompositions',
        subtitle: 'Combine composables under the same screen or file',
        enabled: s.groupRecompositionItemsEnabled,
        apply: (c, v) => c.copyWith(groupRecompositionItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Memory Leaks',
        subtitle: 'Combine leak warnings for the same retained class',
        enabled: s.groupLeaksItemsEnabled,
        apply: (c, v) => c.copyWith(groupLeaksItemsEnabled: v),
      ),
      _GroupItem(
        title: 'Logcat',
        subtitle: 'Combine log entries with the same tag into expandable cards',
        enabled: s.groupLogcatItemsEnabled,
        apply: (c, v) => c.copyWith(groupLogcatItemsEnabled: v),
      ),
    ];
    final onCount = items.where((item) => item.enabled).length;

    return CommonExpandableGroupCard(
      palette: widget.palette,
      title: SettingsLabels.groupingSection,
      subtitle: SettingsLabels.groupingSubtitle,
      countLabel: '$onCount/${items.length}${SettingsLabels.groupingCountSuffix}',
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
