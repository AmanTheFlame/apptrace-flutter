/// Lifecycle event kinds (Android `LifecycleEventEntry.KIND_*`).
abstract final class LifecycleKind {
  static const String activity = 'ACTIVITY';
  static const String fragment = 'FRAGMENT';
  static const String screen = 'SCREEN';
}

/// Filter value meaning "all events" (Android `ActivityLifecycleTracker.EVENTS[0]`).
const String lifecycleAllEvent = 'ALL';

/// Event names shown in the filter row, in Android order.
const List<String> lifecycleEvents = [
  lifecycleAllEvent,
  'CREATED',
  'RESUMED',
  'PAUSED',
  'STOPPED',
  'DESTROYED',
];

/// Maximum number of retained entries (Android `ActivityLifecycleTracker.MAX_ENTRIES`).
const int lifecycleMaxEntries = 200;

/// Single captured lifecycle transition (Android `LifecycleEventEntry`).
class LifecycleEventEntry {
  final int id;
  final String activityName;
  final String fullName;
  final String event;
  final int timestampMillis;
  final int? durationMs;
  final String kind;

  const LifecycleEventEntry({
    required this.id,
    required this.activityName,
    required this.fullName,
    required this.event,
    required this.timestampMillis,
    this.durationMs,
    this.kind = LifecycleKind.activity,
  });

  /// Three-letter kind badge: `FRG`, `SCR`, or `ACT`.
  String get kindLabel => switch (kind) {
    LifecycleKind.fragment => 'FRG',
    LifecycleKind.screen => 'SCR',
    _ => 'ACT',
  };

  /// Group key used to merge repeated transitions of the same component.
  String get groupKey => '$kind:$fullName';

  /// Clipboard text for this entry, including the foreground duration when known.
  String get copyText {
    final durationPart = durationMs == null ? '' : ' ($durationMs ms)';
    return '$kind $event $fullName$durationPart';
  }
}
