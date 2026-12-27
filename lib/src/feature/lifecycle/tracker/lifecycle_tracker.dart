import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'lifecycle_event_entry.dart';

/// Records lifecycle transitions into a bounded, newest-first timeline
/// (Android `ActivityLifecycleTracker`).
///
/// App transitions map to the Android Activity events: launch emits `CREATED`
/// and `RESUMED`, `inactive` emits `PAUSED`, `hidden`/`paused` emit `STOPPED`,
/// and `detached` emits `DESTROYED`. Routes follow the same sequence through
/// [onRouteOpened], [onRoutePaused], [onRouteResumed], and [onRouteClosed].
/// Foreground durations are measured between `RESUMED` and `PAUSED`.
class LifecycleTracker {
  final DateTime Function() _clock;
  final ValueNotifier<List<LifecycleEventEntry>> _entries = ValueNotifier(
    const [],
  );
  final Map<Object, DateTime> _routeResumedAt = {};
  DateTime? _appResumedAt;
  bool _appCreated = false;
  bool _appStopped = false;
  bool _appDestroyed = false;
  int _nextId = 1;

  LifecycleTracker({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  /// Current timeline, newest first. Listeners are notified on every change.
  ValueListenable<List<LifecycleEventEntry>> get entries => _entries;

  /// Records a custom screen transition (Android `recordScreen`).
  void recordScreen({
    required String name,
    String event = 'RESUMED',
    int? durationMs,
  }) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    _append(
      name: _shortName(clean),
      fullName: clean,
      event: event.toUpperCase(),
      durationMs: durationMs,
      kind: LifecycleKind.screen,
    );
  }

  /// Records the app launch (`CREATED`) and the initial foreground (`RESUMED`).
  void onAppCreated() {
    if (_appCreated) return;
    _appCreated = true;
    _append(
      name: _appName,
      fullName: _appFullName,
      event: 'CREATED',
      kind: LifecycleKind.activity,
    );
    _appResume();
  }

  /// Maps a Flutter app lifecycle change onto Activity-style events.
  void onAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _appResume();
      case AppLifecycleState.inactive:
        _appPause();
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _appPause();
        _appStop();
      case AppLifecycleState.detached:
        _appPause();
        _appDestroy();
    }
  }

  /// A page route was pushed: it is created and resumed (Android
  /// `CREATED` + `RESUMED`).
  void onRouteOpened({required Object key, required String name}) {
    _append(
      name: _shortName(name),
      fullName: name,
      event: 'CREATED',
      kind: LifecycleKind.screen,
    );
    onRouteResumed(key: key, name: name);
  }

  /// A route was covered by another route (Android `PAUSED` with duration).
  void onRoutePaused({required Object key, required String name}) {
    final resumedAt = _routeResumedAt.remove(key);
    if (resumedAt == null) return;
    _append(
      name: _shortName(name),
      fullName: name,
      event: 'PAUSED',
      durationMs: _elapsedSince(resumedAt),
      kind: LifecycleKind.screen,
    );
  }

  /// A route became the top route again. No-op if it is already running.
  void onRouteResumed({required Object key, required String name}) {
    if (_routeResumedAt.containsKey(key)) return;
    _routeResumedAt[key] = _clock();
    _append(
      name: _shortName(name),
      fullName: name,
      event: 'RESUMED',
      kind: LifecycleKind.screen,
    );
  }

  /// A route was removed: it is paused if running, then destroyed.
  void onRouteClosed({required Object key, required String name}) {
    onRoutePaused(key: key, name: name);
    _append(
      name: _shortName(name),
      fullName: name,
      event: 'DESTROYED',
      kind: LifecycleKind.screen,
    );
  }

  /// Clears the timeline (Android `clear`).
  void clear() {
    _entries.value = const [];
  }

  static const String _appName = 'App';
  static const String _appFullName = 'AppLifecycle';

  void _appResume() {
    if (_appResumedAt != null) return;
    _appStopped = false;
    _appResumedAt = _clock();
    _append(
      name: _appName,
      fullName: _appFullName,
      event: 'RESUMED',
      kind: LifecycleKind.activity,
    );
  }

  void _appPause() {
    final resumedAt = _appResumedAt;
    if (resumedAt == null) return;
    _appResumedAt = null;
    _append(
      name: _appName,
      fullName: _appFullName,
      event: 'PAUSED',
      durationMs: _elapsedSince(resumedAt),
      kind: LifecycleKind.activity,
    );
  }

  void _appStop() {
    if (_appStopped) return;
    _appStopped = true;
    _append(
      name: _appName,
      fullName: _appFullName,
      event: 'STOPPED',
      kind: LifecycleKind.activity,
    );
  }

  void _appDestroy() {
    if (_appDestroyed) return;
    _appDestroyed = true;
    _append(
      name: _appName,
      fullName: _appFullName,
      event: 'DESTROYED',
      kind: LifecycleKind.activity,
    );
  }

  int _elapsedSince(DateTime start) {
    final elapsed = _clock().difference(start).inMilliseconds;
    return elapsed < 0 ? 0 : elapsed;
  }

  static String _shortName(String fullName) {
    final index = fullName.lastIndexOf('.');
    if (index < 0) return fullName;
    return fullName.substring(index + 1);
  }

  void _append({
    required String name,
    required String fullName,
    required String event,
    required String kind,
    int? durationMs,
  }) {
    final entry = LifecycleEventEntry(
      id: _nextId++,
      activityName: name,
      fullName: fullName,
      event: event,
      timestampMillis: _clock().millisecondsSinceEpoch,
      durationMs: durationMs,
      kind: kind,
    );
    final current = _entries.value;
    final keep = current.length < lifecycleMaxEntries
        ? current
        : current.sublist(0, lifecycleMaxEntries - 1);
    _entries.value = [entry, ...keep];
  }
}
