import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'recomposition_tracker.dart';

class ComposeState {
  const ComposeState({
    this.entries = const [],
    this.filter = 'ALL',
    this.query = '',
  });

  final List<RecompositionEntry> entries;
  final String filter;
  final String query;

  int countFor(String filter) => filter == 'ALL'
      ? entries.length
      : entries.where((e) => e.stability.label == filter).length;

  int get unstableCount => countFor('UNSTABLE');

  List<RecompositionEntry> get filtered {
    final q = query.trim().toLowerCase();
    return entries.where((entry) {
      final statusOk = filter == 'ALL' || entry.stability.label == filter;
      final queryOk =
          q.isEmpty ||
          entry.name.toLowerCase().contains(q) ||
          entry.tag.toLowerCase().contains(q);
      return statusOk && queryOk;
    }).toList();
  }

  ComposeState copyWith({
    List<RecompositionEntry>? entries,
    String? filter,
    String? query,
  }) {
    return ComposeState(
      entries: entries ?? this.entries,
      filter: filter ?? this.filter,
      query: query ?? this.query,
    );
  }
}

final composeProvider = NotifierProvider<ComposeNotifier, ComposeState>(
  ComposeNotifier.new,
);

class ComposeNotifier extends Notifier<ComposeState> {
  bool _disposed = false;

  @override
  ComposeState build() {
    void onTrackerChanged() {
      final next = RecompositionTracker.entries.value;
      // Tracking can fire during another widget's build, so defer the update.
      scheduleMicrotask(() {
        if (!_disposed) state = state.copyWith(entries: next);
      });
    }

    RecompositionTracker.entries.addListener(onTrackerChanged);
    ref.onDispose(() {
      _disposed = true;
      RecompositionTracker.entries.removeListener(onTrackerChanged);
    });
    return ComposeState(entries: RecompositionTracker.entries.value);
  }

  void setFilter(String filter) => state = state.copyWith(filter: filter);

  void setQuery(String query) => state = state.copyWith(query: query);

  void clearAll() => RecompositionTracker.clear();
}
