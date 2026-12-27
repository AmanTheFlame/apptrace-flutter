import 'package:flutter/widgets.dart';

import 'lifecycle_tracker.dart';

/// Records route push, pop, and replace as screen lifecycle events.
///
/// Only [PageRoute]s are tracked, so dialogs and bottom sheets are skipped.
/// Pass [shouldTrack] to exclude AppTrace's own routes.
class AppTraceLifecycleNavigatorObserver extends NavigatorObserver {
  AppTraceLifecycleNavigatorObserver({
    required this.tracker,
    this.shouldTrack,
  });

  final LifecycleTracker tracker;
  final bool Function(Route<dynamic> route)? shouldTrack;

  bool _accepts(Route<dynamic>? route) {
    if (route is! PageRoute<dynamic>) return false;
    return shouldTrack?.call(route) ?? true;
  }

  String _nameOf(Route<dynamic> route) {
    final name = route.settings.name;
    if (name != null && name.isNotEmpty) return name;
    return route.runtimeType.toString();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!_accepts(route)) return;
    if (_accepts(previousRoute)) {
      tracker.onRoutePaused(
        key: previousRoute!,
        name: _nameOf(previousRoute),
      );
    }
    tracker.onRouteOpened(key: route, name: _nameOf(route));
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!_accepts(route)) return;
    tracker.onRouteClosed(key: route, name: _nameOf(route));
    if (_accepts(previousRoute)) {
      tracker.onRouteResumed(
        key: previousRoute!,
        name: _nameOf(previousRoute),
      );
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (!_accepts(route)) return;
    tracker.onRouteClosed(key: route, name: _nameOf(route));
    if (_accepts(previousRoute)) {
      tracker.onRouteResumed(
        key: previousRoute!,
        name: _nameOf(previousRoute),
      );
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (_accepts(oldRoute)) {
      tracker.onRouteClosed(key: oldRoute!, name: _nameOf(oldRoute));
    }
    if (_accepts(newRoute)) {
      tracker.onRouteOpened(key: newRoute!, name: _nameOf(newRoute));
    }
  }
}
