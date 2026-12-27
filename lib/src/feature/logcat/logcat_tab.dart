import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logcat_entry.dart';
import 'logcat_filter.dart';
import 'logcat_group_card.dart';
import 'logcat_notifier.dart';
import 'logcat_parser.dart';
import 'logcat_row.dart';
import 'logcat_state.dart';
import 'logcat_strings.dart';

/// Logcat tab matching `apptrace-android`'s `LogcatScreen`: level tabs, an
/// optional tag/message search, grouped or flat rows, and a clear confirmation.
class LogcatTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final bool searchVisible;
  final int clearTrigger;

  const LogcatTab({
    super.key,
    required this.palette,
    required this.searchVisible,
    required this.clearTrigger,
  });

  @override
  ConsumerState<LogcatTab> createState() => _LogcatTabState();
}

class _LogcatTabState extends ConsumerState<LogcatTab> {
  static const double _loadMoreThreshold = 300;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant LogcatTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.searchVisible && !widget.searchVisible) {
      _searchController.clear();
      ref.read(logcatProvider.notifier).setQuery('');
    }
    if (widget.clearTrigger != oldWidget.clearTrigger) {
      _confirmClear();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.extentAfter < _loadMoreThreshold) {
      ref.read(logcatProvider.notifier).loadMore();
    }
  }

  LogcatStrings get _readStrings =>
      LogcatStrings.of(ref.read(appTraceSettingsProvider).language);

  Future<void> _confirmClear() async {
    final notifier = ref.read(logcatProvider.notifier);
    final count = ref.read(logcatProvider).entries.length;
    if (count == 0) return;
    final s = _readStrings;
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: s.clearTitle,
      message: s.clearMessage(count),
      palette: widget.palette,
      confirmLabel: s.clear,
      strings: AppTraceStrings.of(ref.read(appTraceSettingsProvider).language),
    );
    if (confirmed == true) notifier.clear();
  }

  Future<void> _copy(LogcatEntry entry) async {
    await Clipboard.setData(ClipboardData(text: entry.raw));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(_readStrings.copied(entry.tag))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final state = ref.watch(logcatProvider);
    final notifier = ref.read(logcatProvider.notifier);
    final groupEnabled = ref.watch(
      appTraceSettingsProvider.select((s) => s.groupLogcatItemsEnabled),
    );
    final s = LogcatStrings.of(
      ref.watch(appTraceSettingsProvider.select((settings) => settings.language)),
    );
    const levels = LogcatParser.levels;
    final filtered = LogcatFilter.apply(
      entries: state.entries,
      level: state.level,
      query: state.query,
    );
    final paged = filtered.take(state.visibleCount).toList();

    return ColoredBox(
      color: p.surface,
      child: Column(
        children: [
          CommonTabBar(
            tabs: [for (final level in levels) CommonTabItem(label: level)],
            selectedIndex: levels.indexOf(state.level),
            palette: p,
            onTabSelected: (index) => notifier.selectLevel(levels[index]),
          ),
          if (widget.searchVisible)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: CommonSearchField(
                controller: _searchController,
                palette: p,
                placeholder: s.searchHint,
                autoFocus: true,
                onChanged: notifier.setQuery,
              ),
            ),
          Divider(height: 1, thickness: 1, color: p.outlineVariant),
          Expanded(
            child: filtered.isEmpty
                ? CommonEmptyState(
                    icon: Icons.terminal_rounded,
                    title: s.emptyTitle,
                    subtitle: s.emptySubtitle,
                    palette: p,
                    padding: const EdgeInsets.all(24),
                  )
                : _LogcatList(
                    entries: paged,
                    state: state,
                    groupEnabled: groupEnabled,
                    palette: p,
                    strings: s,
                    scrollController: _scrollController,
                    onToggleEntry: notifier.toggleEntry,
                    onToggleGroup: notifier.toggleGroup,
                    onCopy: _copy,
                  ),
          ),
        ],
      ),
    );
  }
}

class _LogcatList extends StatelessWidget {
  final List<LogcatEntry> entries;
  final LogcatState state;
  final bool groupEnabled;
  final AppTracePalette palette;
  final LogcatStrings strings;
  final ScrollController scrollController;
  final ValueChanged<int> onToggleEntry;
  final ValueChanged<String> onToggleGroup;
  final ValueChanged<LogcatEntry> onCopy;

  const _LogcatList({
    required this.entries,
    required this.state,
    required this.groupEnabled,
    required this.palette,
    required this.strings,
    required this.scrollController,
    required this.onToggleEntry,
    required this.onToggleGroup,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final groups = groupEnabled ? LogcatFilter.groupByTag(entries) : null;
    final itemCount = groups?.length ?? entries.length;

    return Stack(
      children: [
        ListView.builder(
          controller: scrollController,
          padding: EdgeInsets.zero,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            if (groups == null) {
              return _row(entries[index]);
            }
            final group = groups[index];
            if (group.value.length > 1) {
              return LogcatGroupCard(
                tag: group.key,
                entries: group.value,
                expanded: state.expandedGroups.contains(group.key),
                expandedEntryId: state.expandedEntryId,
                palette: palette,
                strings: strings,
                onToggleGroup: () => onToggleGroup(group.key),
                onToggleEntry: onToggleEntry,
                onCopy: onCopy,
              );
            }
            return _row(group.value.first);
          },
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: CommonScrollJumpControls(
              controller: scrollController,
              palette: palette,
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(LogcatEntry entry) {
    return LogcatRow(
      entry: entry,
      expanded: entry.id == state.expandedEntryId,
      palette: palette,
      strings: strings,
      onToggleExpand: () => onToggleEntry(entry.id),
      onCopy: () => onCopy(entry),
    );
  }
}
