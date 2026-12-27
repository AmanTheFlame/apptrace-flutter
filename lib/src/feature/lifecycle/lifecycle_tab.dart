import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_clipboard.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_event_detail_sheet.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_event_row.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_filter_row.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_group_card.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_strings.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/state/lifecycle_notifier.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/state/lifecycle_state.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lifecycle tab: filterable, searchable timeline of app and screen transitions.
class LifecycleTab extends ConsumerStatefulWidget {
  const LifecycleTab({
    super.key,
    required this.palette,
    required this.searchVisible,
    required this.clearTrigger,
  });

  final AppTracePalette palette;
  final bool searchVisible;
  final int clearTrigger;

  @override
  ConsumerState<LifecycleTab> createState() => _LifecycleTabState();
}

class _LifecycleTabState extends ConsumerState<LifecycleTab> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _listController = ScrollController();
  final ScrollController _filterController = ScrollController();

  @override
  void didUpdateWidget(covariant LifecycleTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchVisible && !widget.searchVisible) {
      _searchController.clear();
      ref.read(lifecycleNotifierProvider.notifier).clearQuery();
    }
    if (widget.clearTrigger != oldWidget.clearTrigger && widget.clearTrigger > 0) {
      _confirmClear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _listController.dispose();
    _filterController.dispose();
    super.dispose();
  }

  LifecycleStrings get _strings =>
      LifecycleStrings.of(ref.read(appTraceSettingsProvider).language);

  Future<void> _confirmClear() async {
    final events = ref.read(lifecycleNotifierProvider).events;
    if (events.isEmpty || !mounted) return;
    final language = ref.read(appTraceSettingsProvider).language;
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: _strings.clearTitle,
      message: _strings.clearMessage(events.length),
      palette: widget.palette,
      confirmLabel: AppTraceStrings.of(language).actionClear,
      strings: AppTraceStrings.of(language),
    );
    if (confirmed == true && mounted) {
      ref.read(lifecycleNotifierProvider.notifier).clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    final strings = _strings;
    final state = ref.watch(lifecycleNotifierProvider);
    final notifier = ref.read(lifecycleNotifierProvider.notifier);
    final settings = ref.watch(appTraceSettingsProvider);
    final language = settings.language;
    final grouped = settings.groupLifecycleItemsEnabled;

    if (state.events.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: CommonEmptyState(
          icon: Icons.history,
          title: strings.emptyTitle,
          subtitle: strings.emptySubtitle,
          palette: palette,
        ),
      );
    }

    final visible = state.visibleEvents;

    return Column(
      children: [
        if (widget.searchVisible)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: CommonSearchField(
              controller: _searchController,
              palette: palette,
              placeholder: strings.searchHint,
              onChanged: notifier.setQuery,
              strings: AppTraceStrings.of(language),
            ),
          ),
        LifecycleFilterRow(
          events: lifecycleEvents,
          activeEvent: state.selectedEvent,
          listController: _filterController,
          palette: palette,
          eventCount: state.countFor,
          allLabel: AppTraceStrings.of(language).filterAll,
          onSelectEvent: notifier.selectEvent,
        ),
        Expanded(
          child: Stack(
            children: [
              ListView(
                controller: _listController,
                padding: EdgeInsets.zero,
                children: grouped
                    ? _groupedChildren(state, visible, palette, strings)
                    : _flatChildren(visible, palette, strings),
              ),
              Positioned(
                right: 12,
                bottom: 12,
                child: CommonScrollJumpControls(
                  controller: _listController,
                  palette: palette,
                  strings: AppTraceStrings.of(language),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _flatChildren(
    List<LifecycleEventEntry> visible,
    AppTracePalette palette,
    LifecycleStrings strings,
  ) {
    return [
      for (final entry in visible) ...[
        LifecycleEventRow(
          entry: entry,
          palette: palette,
          onTap: () => _openDetail(entry),
          onCopy: () => copyLifecycleEntry(context, entry, strings),
        ),
        _divider(palette),
      ],
    ];
  }

  List<Widget> _groupedChildren(
    LifecycleState state,
    List<LifecycleEventEntry> visible,
    AppTracePalette palette,
    LifecycleStrings strings,
  ) {
    final notifier = ref.read(lifecycleNotifierProvider.notifier);
    final groups = groupLifecycleEntries(visible);
    return [
      for (final group in groups.entries)
        if (group.value.length == 1)
          ..._flatChildren(group.value, palette, strings)
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: LifecycleGroupCard(
              entries: group.value,
              isExpanded: state.expandedGroups.contains(group.key),
              palette: palette,
              onToggleExpanded: () => notifier.toggleGroup(group.key),
              onEntryTap: _openDetail,
              onEntryCopy: (entry) => copyLifecycleEntry(context, entry, strings),
            ),
          ),
    ];
  }

  Widget _divider(AppTracePalette palette) {
    return Divider(
      height: 1,
      thickness: 1,
      color: palette.outlineVariant.withValues(alpha: 0.5),
    );
  }

  void _openDetail(LifecycleEventEntry entry) {
    final settings = ref.read(appTraceSettingsProvider);
    showLifecycleEventDetailSheet(
      context,
      entry: entry,
      palette: widget.palette,
      strings: LifecycleStrings.of(settings.language),
    );
  }
}
