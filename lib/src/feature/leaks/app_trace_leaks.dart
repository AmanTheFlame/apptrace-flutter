import 'leak_watcher.dart';

/// Public entry point for watching objects for leaks.
abstract final class AppTraceLeaks {
  /// Watches [target]; if it is still reachable after the check delay it is
  /// reported in the Leaks tab.
  static void watch(Object target, {required String name}) {
    LeakWatcher.shared.watch(target, name: name);
  }
}
