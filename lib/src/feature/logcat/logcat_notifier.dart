import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_trace_logcat.dart';
import 'logcat_filter.dart';
import 'logcat_state.dart';

final logcatProvider = NotifierProvider<LogcatNotifier, LogcatState>(
  LogcatNotifier.new,
);

class LogcatNotifier extends Notifier<LogcatState> {
  @override
  LogcatState build() {
    final buffer = AppTraceLogcat.buffer;
    final subscription = buffer.changes.listen(
      (_) => state = state.copyWith(entries: buffer.entries),
    );
    ref.onDispose(subscription.cancel);
    return LogcatState(entries: buffer.entries);
  }

  void selectLevel(String level) {
    state = state.copyWith(level: level, visibleCount: logcatPageSize);
  }

  void setQuery(String query) {
    state = state.copyWith(query: query, visibleCount: logcatPageSize);
  }

  void toggleEntry(int id) {
    final next = state.expandedEntryId == id ? null : id;
    state = state.copyWith(
      expandedEntryId: next,
      clearExpandedEntry: next == null,
    );
  }

  void toggleGroup(String tag) {
    final next = {...state.expandedGroups};
    if (!next.add(tag)) next.remove(tag);
    state = state.copyWith(expandedGroups: next);
  }

  void loadMore() {
    final total = LogcatFilter.apply(
      entries: state.entries,
      level: state.level,
      query: state.query,
    ).length;
    if (state.visibleCount >= total) return;
    state = state.copyWith(visibleCount: state.visibleCount + logcatPageSize);
  }

  void clear() => AppTraceLogcat.buffer.clear();
}
