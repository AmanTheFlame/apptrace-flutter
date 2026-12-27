import 'recomposition_tracker.dart';

/// Flutter counterpart of Android's `AppTrace.trackRecomposition("ScreenName")`.
///
/// Call [track] from a widget's `build` to count rebuilds of that widget and
/// flag unstable hotspots in the Compose tab of Device Studio.
abstract final class AppTraceCompose {
  static void track(String name, {String tag = ''}) {
    RecompositionTracker.record(name, tag: tag);
  }
}
