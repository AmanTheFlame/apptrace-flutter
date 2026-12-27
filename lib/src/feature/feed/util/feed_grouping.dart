import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/feed_strings.dart';
import 'package:apptrace_flutter/src/feature/feed/mvi/feed_notifier.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';

/// Grouped representation of matching [UnifiedFeedItem]s, mirroring
/// `apptrace-android`'s `FeedGroup`.
class FeedGroup {
  final String key;
  final String badge;
  final String title;
  final String? subtitle;
  final List<UnifiedFeedItem> items;
  final bool isError;
  final bool isGrouped;

  const FeedGroup({
    required this.key,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.items,
    required this.isError,
    required this.isGrouped,
  });
}

/// Groups [items] per category flag while preserving newest-first order.
/// Items whose category flag is off stay as ungrouped singletons.
List<FeedGroup> groupFeedItems(
  List<UnifiedFeedItem> items, {
  bool groupHttp = true,
  bool groupEvents = true,
  bool groupCrashes = true,
  bool groupAnrs = true,
  FeedStrings strings = FeedStrings.english,
}) {
  if (items.isEmpty) return const [];
  final grouped = <String, (bool, List<UnifiedFeedItem>)>{};
  for (final item in items) {
    final shouldGroup = _isGroupingEnabledFor(
      item,
      groupHttp: groupHttp,
      groupEvents: groupEvents,
      groupCrashes: groupCrashes,
      groupAnrs: groupAnrs,
    );
    final key = shouldGroup ? feedGroupKey(item) : 'SINGLE:${item.id}';
    grouped
        .putIfAbsent(key, () => (shouldGroup, <UnifiedFeedItem>[]))
        .$2
        .add(item);
  }
  return [
    for (final entry in grouped.entries)
      _buildGroup(entry.key, entry.value.$1, entry.value.$2, strings),
  ];
}

FeedGroup _buildGroup(
  String key,
  bool shouldGroup,
  List<UnifiedFeedItem> list,
  FeedStrings strings,
) {
  final latest = list.first;
  final isGrouped = shouldGroup && list.length > 1;
  switch (latest) {
    case NetworkFeedItem(:final log):
      final statusText = log.statusCode?.toString() ?? strings.statusError;
      final durText = log.durationMs != null ? ' • ${log.durationMs} ms' : '';
      final hasError = list.any(
        (entry) =>
            entry is NetworkFeedItem &&
            (entry.log.error != null || (entry.log.statusCode ?? 0) >= 400),
      );
      return FeedGroup(
        key: key,
        badge: log.method.toUpperCase(),
        title: normalizedEndpointPath(log.url),
        subtitle: strings.latestSummary('$statusText$durText'),
        items: list,
        isError: hasError,
        isGrouped: isGrouped,
      );
    case EventFeedItem(:final event):
      final badge = switch (event.type) {
        TraceEventType.crash => strings.badgeCrash,
        TraceEventType.anr => strings.badgeAnr,
        TraceEventType.event => strings.badgeEvent,
      };
      final subtitle = event.subtitle.isNotEmpty
          ? event.subtitle
          : (event.meta.isNotEmpty ? event.meta : null);
      return FeedGroup(
        key: key,
        badge: badge,
        title: event.title.isNotEmpty ? event.title : badge,
        subtitle: subtitle,
        items: list,
        isError:
            event.type == TraceEventType.crash ||
            event.type == TraceEventType.anr,
        isGrouped: isGrouped,
      );
  }
}

bool _isGroupingEnabledFor(
  UnifiedFeedItem item, {
  required bool groupHttp,
  required bool groupEvents,
  required bool groupCrashes,
  required bool groupAnrs,
}) {
  return switch (item) {
    NetworkFeedItem() => groupHttp,
    EventFeedItem(:final event) => switch (event.type) {
      TraceEventType.event => groupEvents,
      TraceEventType.crash => groupCrashes,
      TraceEventType.anr => groupAnrs,
    },
  };
}

/// Key shared by items that belong to the same HTTP endpoint, event name,
/// crash title, or ANR title.
String feedGroupKey(UnifiedFeedItem item) {
  switch (item) {
    case NetworkFeedItem(:final log):
      final path = normalizedEndpointPath(log.url).toLowerCase();
      return 'NET:${log.method.toUpperCase()}:$path';
    case EventFeedItem(:final event):
      final title = event.title.trim().toLowerCase();
      return switch (event.type) {
        TraceEventType.crash => 'CRASH:$title',
        TraceEventType.anr => 'ANR:$title',
        TraceEventType.event => 'EVT:$title:${event.meta.trim().toLowerCase()}',
      };
  }
}

/// Strips fragment and query, keeping only the path when the URL has a scheme.
String normalizedEndpointPath(String url) {
  final noFragment = url.split('#').first;
  final noQuery = noFragment.split('?').first;
  final schemeIdx = noQuery.indexOf('://');
  if (schemeIdx >= 0) {
    final afterScheme = noQuery.substring(schemeIdx + 3);
    final slashIdx = afterScheme.indexOf('/');
    if (slashIdx < 0) return '/';
    final path = afterScheme.substring(slashIdx);
    return path.isEmpty ? '/' : path;
  }
  return noQuery.isEmpty ? url : noQuery;
}

/// Data key for events without a source; display text is localized in [FeedStrings].
const feedOtherSourceKey = 'Other';

/// Event source label: trimmed `meta`, or [feedOtherSourceKey] when blank.
String eventSourceLabel(TraceEvent event) {
  final trimmed = event.meta.trim();
  return trimmed.isEmpty ? feedOtherSourceKey : trimmed;
}

/// Counts EVENT-type events by source, preserving insertion order.
Map<String, int> eventSourceCounts(List<TraceEvent> events) {
  final counts = <String, int>{};
  for (final event in events) {
    if (event.type != TraceEventType.event) continue;
    final source = eventSourceLabel(event);
    counts[source] = (counts[source] ?? 0) + 1;
  }
  return counts;
}

/// True only when events come from two or more distinct sources.
bool hasMultipleEventSources(Map<String, int> counts) => counts.length > 1;

/// Total logs for `ALL`, otherwise a case-insensitive method match (Android `FeedViewModel.methodCount`).
int feedMethodCount(List<NetworkLog> logs, String method) => method == 'ALL'
    ? logs.length
    : logs.where((l) => l.method.toUpperCase() == method.toUpperCase()).length;

/// Keeps only events from [source], the `ALL` sentinel keeping everything.
List<UnifiedFeedItem> filterFeedItemsBySource(
  List<UnifiedFeedItem> items,
  String source,
) {
  if (source == feedAllSources) return items;
  return items
      .where(
        (item) =>
            item is EventFeedItem &&
            item.event.type == TraceEventType.event &&
            eventSourceLabel(item.event) == source,
      )
      .toList();
}
