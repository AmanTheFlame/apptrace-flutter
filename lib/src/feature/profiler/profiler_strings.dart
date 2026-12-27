/// Strings for the Profiler tab, copied verbatim from apptrace-android.
abstract final class ProfilerStrings {
  static const String pluginKey = 'profiler';
  static const String pluginLabel = 'Profiler';
  static const String pluginDescription =
      'Live FPS, dropped frames, JVM/native heap, and thread count.';

  static const String frameRateLabel = 'Frame Rate';
  static const String jvmHeapLabel = 'JVM Heap Memory';
  static const String nativeHeapLabel = 'Native Heap Memory';
  static const String threadsLabel = 'Active Threads';

  static const String jvmHeapSubtitle = 'Managed Kotlin/Java allocations';
  static const String nativeHeapSubtitle =
      'Bitmaps, graphics, and NDK allocations';
  static const String threadsSubtitle = 'Live threads inside this app process';

  static const String resetJank = 'Reset Jank Counter';

  /// Shown for metrics that have no Flutter equivalent.
  static const String unavailableValue = '—';

  static String fpsValue(int fps) => '$fps FPS';

  static String slowFramesSubtitle(int droppedFrames) =>
      '$droppedFrames slow frames (>20 ms) this session';
}
