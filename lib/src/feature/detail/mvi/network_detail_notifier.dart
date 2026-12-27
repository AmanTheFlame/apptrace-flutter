import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/network_mock_logic.dart';

class NetworkDetailState {
  final bool showSearch;
  final String searchQuery;
  final int activeMatchIndex;
  final bool showShareSheet;
  final MockRule? pendingMockDraft;

  const NetworkDetailState({
    this.showSearch = false,
    this.searchQuery = '',
    this.activeMatchIndex = 0,
    this.showShareSheet = false,
    this.pendingMockDraft,
  });
}

final networkDetailProvider =
    NotifierProvider.autoDispose<NetworkDetailNotifier, NetworkDetailState>(
      NetworkDetailNotifier.new,
    );

class NetworkDetailNotifier extends AutoDisposeNotifier<NetworkDetailState> {
  @override
  NetworkDetailState build() => const NetworkDetailState();

  void toggleSearch() {
    final show = !state.showSearch;
    state = NetworkDetailState(
      showSearch: show,
      searchQuery: show ? state.searchQuery : '',
      activeMatchIndex: 0,
      showShareSheet: state.showShareSheet,
      pendingMockDraft: state.pendingMockDraft,
    );
  }

  void updateSearchQuery(String query) {
    state = NetworkDetailState(
      showSearch: state.showSearch,
      searchQuery: query,
      showShareSheet: state.showShareSheet,
      pendingMockDraft: state.pendingMockDraft,
    );
  }

  /// Moves to the next match, wrapping around [matchCount].
  void nextMatch(int matchCount) => _moveMatch(1, matchCount);

  void previousMatch(int matchCount) => _moveMatch(-1, matchCount);

  void _moveMatch(int delta, int matchCount) {
    if (matchCount <= 0) return;
    final next = (state.activeMatchIndex + delta) % matchCount;
    state = NetworkDetailState(
      showSearch: state.showSearch,
      searchQuery: state.searchQuery,
      activeMatchIndex: next < 0 ? next + matchCount : next,
      showShareSheet: state.showShareSheet,
      pendingMockDraft: state.pendingMockDraft,
    );
  }

  void openShareSheet() => _setShareSheet(true);

  void dismissShareSheet() => _setShareSheet(false);

  void _setShareSheet(bool show) {
    state = NetworkDetailState(
      showSearch: state.showSearch,
      searchQuery: state.searchQuery,
      activeMatchIndex: state.activeMatchIndex,
      showShareSheet: show,
      pendingMockDraft: state.pendingMockDraft,
    );
  }

  void createMockFromResponse(NetworkLog log) {
    state = NetworkDetailState(
      showSearch: state.showSearch,
      searchQuery: state.searchQuery,
      activeMatchIndex: state.activeMatchIndex,
      showShareSheet: state.showShareSheet,
      pendingMockDraft: buildMockDraftFromResponse(log),
    );
  }

  void clearMockDraft() {
    state = NetworkDetailState(
      showSearch: state.showSearch,
      searchQuery: state.searchQuery,
      activeMatchIndex: state.activeMatchIndex,
      showShareSheet: state.showShareSheet,
    );
  }
}
