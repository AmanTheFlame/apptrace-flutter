import 'logcat_entry.dart';

const int logcatPageSize = 20;

class LogcatState {
  final List<LogcatEntry> entries;
  final String level;
  final String query;
  final int visibleCount;
  final int? expandedEntryId;
  final Set<String> expandedGroups;

  const LogcatState({
    required this.entries,
    this.level = 'ALL',
    this.query = '',
    this.visibleCount = logcatPageSize,
    this.expandedEntryId,
    this.expandedGroups = const {},
  });

  LogcatState copyWith({
    List<LogcatEntry>? entries,
    String? level,
    String? query,
    int? visibleCount,
    int? expandedEntryId,
    bool clearExpandedEntry = false,
    Set<String>? expandedGroups,
  }) {
    return LogcatState(
      entries: entries ?? this.entries,
      level: level ?? this.level,
      query: query ?? this.query,
      visibleCount: visibleCount ?? this.visibleCount,
      expandedEntryId: clearExpandedEntry
          ? null
          : expandedEntryId ?? this.expandedEntryId,
      expandedGroups: expandedGroups ?? this.expandedGroups,
    );
  }
}
