import 'package:apptrace_flutter/src/feature/lifecycle/tracker/app_trace_lifecycle.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_tracker.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/state/lifecycle_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracker backing the lifecycle tab. Tests override this provider.
final lifecycleTrackerProvider = Provider<LifecycleTracker>(
  (ref) => AppTraceLifecycle.tracker,
);

final lifecycleNotifierProvider =
    NotifierProvider.autoDispose<LifecycleNotifier, LifecycleState>(
      LifecycleNotifier.new,
    );

class LifecycleNotifier extends AutoDisposeNotifier<LifecycleState> {
  late LifecycleTracker _tracker;

  @override
  LifecycleState build() {
    _tracker = ref.watch(lifecycleTrackerProvider);
    void sync() {
      state = state.copyWith(events: _tracker.entries.value);
    }

    _tracker.entries.addListener(sync);
    ref.onDispose(() => _tracker.entries.removeListener(sync));
    return LifecycleState(events: _tracker.entries.value);
  }

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void clearQuery() {
    state = state.copyWith(query: '');
  }

  void selectEvent(String event) {
    state = state.copyWith(selectedEvent: event);
  }

  void toggleGroup(String key) {
    final expanded = {...state.expandedGroups};
    if (!expanded.remove(key)) expanded.add(key);
    state = state.copyWith(expandedGroups: expanded);
  }

  /// Removes every captured event from the tracker.
  void clear() {
    _tracker.clear();
  }
}

/// Groups [entries] by [LifecycleEventEntry.groupKey], keeping first-seen order.
Map<String, List<LifecycleEventEntry>> groupLifecycleEntries(
  List<LifecycleEventEntry> entries,
) {
  final groups = <String, List<LifecycleEventEntry>>{};
  for (final entry in entries) {
    groups.putIfAbsent(entry.groupKey, () => []).add(entry);
  }
  return groups;
}
