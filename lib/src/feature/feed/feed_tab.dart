import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/apptrace_feature_detail.dart';
import 'package:apptrace_flutter/src/feature/feed/mvi/feed_notifier.dart';
import 'package:apptrace_flutter/src/feature/feed/feed_strings.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_grouping.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_tones.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_event_source_row.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_filter_chips_row.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_item_row.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_method_filter_row.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_page.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_intent.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_notifier.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';

/// Tab 0: unified Activity feed showing HTTP calls, crashes, ANRs, and events.
///
/// Business state (page, search, method, pagination, selection) lives in the
/// inspector and feed Riverpod notifiers; this widget only wires controllers.
class AppTraceFeedTab extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final AppTraceSettings settings;
  final List<NetworkLog> logs;
  final List<TraceEvent> events;
  final VoidCallback onOpenSettings;
  final void Function(Set<String> logIds, Set<String> eventIds)? onDeleteItems;
  final EdgeInsetsGeometry? padding;
  final bool isLoading;

  const AppTraceFeedTab({
    super.key,
    required this.palette,
    required this.settings,
    required this.logs,
    required this.events,
    required this.onOpenSettings,
    this.onDeleteItems,
    this.padding,
    this.isLoading = false,
  });

  @override
  ConsumerState<AppTraceFeedTab> createState() => _AppTraceFeedTabState();
}

class _AppTraceFeedTabState extends ConsumerState<AppTraceFeedTab> {
  static const int _loadMoreThresholdPx = 200;
  static const int _httpPageIndex = 1;
  static const int _eventPageIndex = 4;

  late final PageController _pageController;
  late final List<ScrollController> _scrollControllers;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initialPage = ref.read(inspectorNotifierProvider).activeFeedPageIndex;
    _pageController = PageController(initialPage: initialPage);
    _scrollControllers = List.generate(InspectorState.feedPages.length, (i) {
      final controller = ScrollController();
      controller.addListener(() => _maybeLoadMore(i));
      return controller;
    });
  }

  @override
  void didUpdateWidget(covariant AppTraceFeedTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.logs, widget.logs) &&
        identical(oldWidget.events, widget.events)) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reconcileSelectionAndSource();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    for (final controller in _scrollControllers) {
      controller.dispose();
    }
    _searchController.dispose();
    super.dispose();
  }

  InspectorState _viewState() => ref
      .read(inspectorNotifierProvider)
      .copyWith(logs: widget.logs, events: widget.events);

  Set<String> _validSelectionKeys() => {
    for (final log in widget.logs) feedLogKey(log.id),
    for (final event in widget.events) feedEventKey(event.id),
  };

  void _reconcileSelectionAndSource() {
    final feedNotifier = ref.read(feedNotifierProvider.notifier);
    feedNotifier.pruneSelection(_validSelectionKeys());
    feedNotifier.syncEventSource(eventSourceCounts(widget.events).keys.toSet());
  }

  List<UnifiedFeedItem> _pageItems(
    InspectorState view,
    FeedState feed,
    int pageIndex,
  ) {
    final items = view.filteredItemsFor(InspectorState.feedPages[pageIndex]);
    return pageIndex == _eventPageIndex
        ? filterFeedItemsBySource(items, feed.activeEventSource)
        : items;
  }

  /// Loads the next page of rows once the scroll position nears the bottom.
  void _maybeLoadMore(int pageIndex) {
    final controller = _scrollControllers[pageIndex];
    if (!controller.hasClients) return;
    final position = controller.position;
    if (position.maxScrollExtent - position.pixels > _loadMoreThresholdPx) {
      return;
    }
    final feed = ref.read(feedNotifierProvider);
    final total = _pageItems(_viewState(), feed, pageIndex).length;
    if (feed.visibleCountFor(pageIndex) >= total) return;
    ref.read(feedNotifierProvider.notifier).loadMore(pageIndex, total);
  }

  /// Switches the feed page, clearing selection, closing search, and resetting pagination.
  void _selectPage(int index) {
    final inspectorNotifier = ref.read(inspectorNotifierProvider.notifier);
    inspectorNotifier.dispatch(SelectFeedPage(index));
    ref.read(feedNotifierProvider.notifier)
      ..clearSelection()
      ..resetPagination(index);
    if (ref.read(inspectorNotifierProvider).showFeedSearch) {
      inspectorNotifier.dispatch(const ToggleFeedSearch());
    }
  }

  Future<void> _confirmDeleteSelected(
    AppTracePalette p,
    Set<String> selectedKeys,
  ) async {
    final count = selectedKeys.length;
    if (count == 0) return;
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: FeedStrings.of(widget.settings.language).deleteItemsTitle(count),
      message: FeedStrings.of(widget.settings.language)
          .deleteItemsMessage(count),
      palette: p,
    );
    if (confirmed == true && mounted) {
      final logIds = selectedKeys
          .where((k) => k.startsWith('log_'))
          .map((k) => k.substring(4))
          .toSet();
      final eventIds = selectedKeys
          .where((k) => k.startsWith('ev_'))
          .map((k) => k.substring(3))
          .toSet();
      widget.onDeleteItems?.call(logIds, eventIds);
      ref.read(feedNotifierProvider.notifier).clearSelection();
    }
  }

  void _openItem(UnifiedFeedItem item, int feedCount, AppTraceStrings s) {
    ref
        .read(inspectorNotifierProvider.notifier)
        .dispatch(MarkItemSeen(feedItemId(item)));
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => switch (item) {
          NetworkFeedItem(:final log) => AppTraceActionDetailScreen.network(
            log: log,
            palette: widget.palette,
            feedCount: feedCount,
            strings: s,
          ),
          EventFeedItem(:final event) => AppTraceActionDetailScreen.event(
            event: event,
            palette: widget.palette,
            feedCount: feedCount,
            strings: s,
          ),
        },
      ),
    );
  }

  Widget _row(
    UnifiedFeedItem item,
    int feedCount,
    InspectorState inspector,
    FeedState feed,
    AppTraceStrings s,
  ) {
    final key = feedItemSelectionKey(item);
    final feedNotifier = ref.read(feedNotifierProvider.notifier);
    return FeedItemRow(
      item: item,
      palette: widget.palette,
      strings: s,
      compact: widget.settings.compactDensity,
      isSeen: inspector.seenItemIds.contains(feedItemId(item)),
      isSelected: feed.selectedKeys.contains(key),
      onTap: () {
        if (feed.inSelectionMode) {
          feedNotifier.toggleSelection(key);
        } else {
          _openItem(item, feedCount, s);
        }
      },
      onLongPress: () => feedNotifier.toggleSelection(key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = AppTraceStrings.of(widget.settings.language);
    final feedStrings = FeedStrings.of(widget.settings.language);
    final inspector = ref.watch(inspectorNotifierProvider);
    final feed = ref.watch(feedNotifierProvider);
    final view = inspector.copyWith(logs: widget.logs, events: widget.events);
    final feedNotifier = ref.read(feedNotifierProvider.notifier);

    ref.listen(inspectorNotifierProvider.select((state) => state.feedSearch), (
      _,
      next,
    ) {
      if (_searchController.text != next) _searchController.text = next;
    });
    ref.listen(
      inspectorNotifierProvider.select((state) => state.activeFeedPageIndex),
      (_, next) {
        if (!_pageController.hasClients) return;
        if ((_pageController.page ?? 0).round() == next) return;
        _pageController.animateToPage(
          next,
          duration: AppTraceTokens.surfaceEnter,
          curve: Curves.easeOutCubic,
        );
      },
    );

    final eventCounts = eventSourceCounts(widget.events);
    final crashCount = widget.events
        .where((e) => e.type == TraceEventType.crash)
        .length;
    final anrCount = widget.events
        .where((e) => e.type == TraceEventType.anr)
        .length;
    final eventCount = widget.events
        .where((e) => e.type == TraceEventType.event)
        .length;
    final totalCount = widget.logs.length + widget.events.length;
    final activePage = inspector.activeFeedPageIndex;
    final selectedKeys = feed.selectedKeys;
    final inSelection = feed.inSelectionMode;

    final pageItems = [
      for (var i = 0; i < InspectorState.feedPages.length; i++)
        _pageItems(view, feed, i),
    ];
    final activeKeys = {
      for (final item in pageItems[activePage]) feedItemSelectionKey(item),
    };
    final allSelected =
        activeKeys.isNotEmpty && selectedKeys.containsAll(activeKeys);

    final compact = widget.settings.compactDensity;
    final resolvedPadding =
        (widget.padding ?? const EdgeInsets.all(AppTraceTokens.gutterLg))
            .resolve(Directionality.of(context));
    final sidePadding = EdgeInsets.fromLTRB(
      resolvedPadding.left,
      0,
      resolvedPadding.right,
      4,
    );

    return PopScope(
      canPop: !inSelection,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && inSelection) feedNotifier.clearSelection();
      },
      child: Padding(
        padding: EdgeInsets.only(top: resolvedPadding.top),
        child: Column(
          children: [
            if (inspector.showFeedSearch)
              Padding(
                padding: sidePadding,
                child: CommonSearchField(
                  controller: _searchController,
                  palette: p,
                  placeholder: s.searchFeedHint,
                  onChanged: (q) => ref
                      .read(inspectorNotifierProvider.notifier)
                      .dispatch(UpdateFeedSearch(q)),
                  autoFocus: true,
                  strings: s,
                ),
              ),
            Padding(
              padding: sidePadding.copyWith(top: 8),
              child: inSelection
                  ? CommonSelectionBar(
                      selectedCount: selectedKeys.length,
                      allSelected: allSelected,
                      palette: p,
                      strings: s,
                      onToggleSelectAll: () =>
                          feedNotifier.toggleSelectAll(activeKeys),
                      onDeleteClick: () =>
                          _confirmDeleteSelected(p, selectedKeys),
                    )
                  : FeedFilterChipsRow(
                      palette: p,
                      labels: [
                        '${s.filterAll} ($totalCount)',
                        '${s.filterHttp} (${widget.logs.length})',
                        '${s.filterCrashes} ($crashCount)',
                        '${s.filterAnr} ($anrCount)',
                        '${s.filterEvents} ($eventCount)',
                      ],
                      selectedIndex: activePage,
                      onSelect: _selectPage,
                    ),
            ),
            if (!inSelection && activePage == _httpPageIndex)
              Padding(
                padding: sidePadding,
                child: FeedMethodFilterRow(
                  palette: p,
                  methods: InspectorState.httpMethods,
                  counts: {
                    for (final m in InspectorState.httpMethods)
                      m: feedMethodCount(widget.logs, m),
                  },
                  activeMethod: inspector.activeHttpMethod,
                  onSelect: (m) => ref
                      .read(inspectorNotifierProvider.notifier)
                      .dispatch(SelectHttpMethod(m)),
                ),
              ),
            if (!inSelection &&
                activePage == _eventPageIndex &&
                hasMultipleEventSources(eventCounts))
              Padding(
                padding: sidePadding,
                child: FeedEventSourceRow(
                  palette: p,
                  allLabel: s.filterAll,
                  strings: feedStrings,
                  totalCount: eventCount,
                  counts: eventCounts,
                  activeSource: feed.activeEventSource,
                  onSelect: feedNotifier.selectEventSource,
                ),
              ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: InspectorState.feedPages.length,
                onPageChanged: _selectPage,
                itemBuilder: (context, pageIndex) {
                  final items = pageItems[pageIndex];
                  final visible = items
                      .take(feed.visibleCountFor(pageIndex))
                      .toList();
                  final groups = groupFeedItems(
                    visible,
                    groupHttp: widget.settings.groupHttpItemsEnabled,
                    groupEvents: widget.settings.groupEventItemsEnabled,
                    groupCrashes: widget.settings.groupCrashItemsEnabled,
                    groupAnrs: widget.settings.groupAnrItemsEnabled,
                    strings: feedStrings,
                  );
                  return Stack(
                    children: [
                      FeedPage(
                        groups: groups,
                        expandedGroupKeys: feed.expandedGroupKeys,
                        onToggleGroup: feedNotifier.toggleGroupExpanded,
                        controller: _scrollControllers[pageIndex],
                        palette: p,
                        strings: s,
                        isLoading: widget.isLoading && widget.logs.isEmpty,
                        isSearching: inspector.feedSearch.trim().isNotEmpty,
                        padding: compact
                            ? EdgeInsets.only(bottom: resolvedPadding.bottom)
                            : EdgeInsets.fromLTRB(
                                resolvedPadding.left,
                                0,
                                resolvedPadding.right,
                                resolvedPadding.bottom,
                              ),
                        groupPadding: compact
                            ? EdgeInsets.symmetric(
                                horizontal: resolvedPadding.left,
                              )
                            : EdgeInsets.zero,
                        rowBuilder: (item) =>
                            _row(item, items.length, inspector, feed, s),
                      ),
                      Positioned(
                        right: resolvedPadding.right + 4,
                        bottom: resolvedPadding.bottom + 4,
                        child: CommonScrollJumpControls(
                          controller: _scrollControllers[pageIndex],
                          palette: p,
                          strings: s,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
