import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';

/// Immutable lifecycle screen state: captured events plus search, filter, and group expansion.
class LifecycleState {
  const LifecycleState({
    this.events = const [],
    this.query = '',
    this.selectedEvent = lifecycleAllEvent,
    this.expandedGroups = const {},
  });

  final List<LifecycleEventEntry> events;
  final String query;
  final String selectedEvent;
  final Set<String> expandedGroups;

  /// Events matching the active search query and event filter, newest first.
  List<LifecycleEventEntry> get visibleEvents {
    final needle = query.trim().toLowerCase();
    return events.where((entry) {
      if (selectedEvent != lifecycleAllEvent && entry.event != selectedEvent) {
        return false;
      }
      if (needle.isEmpty) return true;
      return entry.activityName.toLowerCase().contains(needle) ||
          entry.fullName.toLowerCase().contains(needle) ||
          entry.event.toLowerCase().contains(needle);
    }).toList();
  }

  /// Number of captured events whose event name is [event] (all events for [lifecycleAllEvent]).
  int countFor(String event) {
    if (event == lifecycleAllEvent) return events.length;
    return events.where((entry) => entry.event == event).length;
  }

  LifecycleState copyWith({
    List<LifecycleEventEntry>? events,
    String? query,
    String? selectedEvent,
    Set<String>? expandedGroups,
  }) {
    return LifecycleState(
      events: events ?? this.events,
      query: query ?? this.query,
      selectedEvent: selectedEvent ?? this.selectedEvent,
      expandedGroups: expandedGroups ?? this.expandedGroups,
    );
  }
}
