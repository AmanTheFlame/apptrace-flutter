import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Default number of feed rows rendered per page (`AppTraceConstants.DEFAULT_PAGE_SIZE`).
const int feedPageSize = 20;

/// Sentinel source value meaning "all event sources" (Android `"ALL"`).
const String feedAllSources = 'ALL';

/// Feed-only UI state mirroring Android `FeedContent`'s remembered state:
/// per-page pagination, long-press multi-selection, and the event-source filter.
class FeedState {
  final Map<int, int> pageVisibleCounts;
  final Set<String> selectedKeys;
  final String activeEventSource;
  final Set<String> expandedGroupKeys;

  const FeedState({
    this.pageVisibleCounts = const {},
    this.selectedKeys = const {},
    this.activeEventSource = feedAllSources,
    this.expandedGroupKeys = const {},
  });

  bool get inSelectionMode => selectedKeys.isNotEmpty;

  int visibleCountFor(int pageIndex) =>
      pageVisibleCounts[pageIndex] ?? feedPageSize;

  FeedState copyWith({
    Map<int, int>? pageVisibleCounts,
    Set<String>? selectedKeys,
    String? activeEventSource,
    Set<String>? expandedGroupKeys,
  }) => FeedState(
    pageVisibleCounts: pageVisibleCounts ?? this.pageVisibleCounts,
    selectedKeys: selectedKeys ?? this.selectedKeys,
    activeEventSource: activeEventSource ?? this.activeEventSource,
    expandedGroupKeys: expandedGroupKeys ?? this.expandedGroupKeys,
  );
}

final feedNotifierProvider = NotifierProvider<FeedNotifier, FeedState>(
  FeedNotifier.new,
);

/// Riverpod equivalent of Android `FeedViewModel` plus the feed selection
/// and event-source state that `FeedContent` kept in `remember` blocks.
class FeedNotifier extends Notifier<FeedState> {
  @override
  FeedState build() => const FeedState();

  void loadMore(int pageIndex, int totalCount) {
    final currentVisible = state.visibleCountFor(pageIndex);
    final next = (currentVisible + feedPageSize).clamp(0, totalCount).toInt();
    state = state.copyWith(
      pageVisibleCounts: {...state.pageVisibleCounts, pageIndex: next},
    );
  }

  void resetPagination(int pageIndex) {
    if (state.pageVisibleCounts[pageIndex] == feedPageSize) return;
    state = state.copyWith(
      pageVisibleCounts: {...state.pageVisibleCounts, pageIndex: feedPageSize},
    );
  }

  void toggleSelection(String key) {
    final next = Set<String>.from(state.selectedKeys);
    if (!next.add(key)) next.remove(key);
    state = state.copyWith(selectedKeys: next);
  }

  /// Selects every key in [pageKeys], or clears the selection when all are
  /// already selected (matches Android `CommonSelectionBar` toggle).
  void toggleSelectAll(Set<String> pageKeys) {
    final allSelected =
        pageKeys.isNotEmpty && state.selectedKeys.containsAll(pageKeys);
    state = state.copyWith(
      selectedKeys: allSelected ? <String>{} : Set<String>.from(pageKeys),
    );
  }

  void clearSelection() {
    if (state.selectedKeys.isEmpty) return;
    state = state.copyWith(selectedKeys: const {});
  }

  /// Drops selected keys that no longer exist in the feed.
  void pruneSelection(Set<String> validKeys) {
    if (state.selectedKeys.isEmpty) return;
    final pruned = state.selectedKeys.intersection(validKeys);
    if (pruned.length != state.selectedKeys.length) {
      state = state.copyWith(selectedKeys: pruned);
    }
  }

  void selectEventSource(String source) {
    state = state.copyWith(activeEventSource: source);
  }

  void toggleGroupExpanded(String key) {
    final next = Set<String>.from(state.expandedGroupKeys);
    if (!next.add(key)) next.remove(key);
    state = state.copyWith(expandedGroupKeys: next);
  }

  /// Resets the source filter to "all" when its source disappears.
  void syncEventSource(Set<String> availableSources) {
    if (state.activeEventSource != feedAllSources &&
        !availableSources.contains(state.activeEventSource)) {
      state = state.copyWith(activeEventSource: feedAllSources);
    }
  }
}
