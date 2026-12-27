import 'package:flutter/widgets.dart';

import 'lifecycle_tracker.dart';

/// Connects the process-wide [LifecycleTracker] to Flutter's app lifecycle.
///
/// For screen events, also add [AppTraceLifecycleNavigatorObserver] to
/// `MaterialApp.navigatorObservers`.
class AppTraceLifecycle with WidgetsBindingObserver {
  AppTraceLifecycle._();

  static final AppTraceLifecycle _instance = AppTraceLifecycle._();
  static final LifecycleTracker tracker = LifecycleTracker();
  static bool _installed = false;

  /// Registers the app lifecycle observer and records the launch. Safe to call repeatedly.
  static void install() {
    if (_installed) return;
    _installed = true;
    WidgetsBinding.instance.addObserver(_instance);
    tracker.onAppCreated();
    final state = WidgetsBinding.instance.lifecycleState;
    if (state != null) tracker.onAppLifecycleState(state);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    tracker.onAppLifecycleState(state);
  }
}
