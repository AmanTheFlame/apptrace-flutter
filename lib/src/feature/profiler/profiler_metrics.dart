/// Frame statistics for the Profiler tab, ported from ProfilerContent.kt.
class FrameMetricsTracker {
  /// A frame gap above this many milliseconds counts as a slow (dropped) frame.
  static const int slowFrameThresholdMs = 20;

  /// Frames are counted over this window to produce FPS.
  static const int fpsWindowMicros = 1000000;

  int _fps = 60;
  int _droppedFrames = 0;
  int? _lastFrameMicros;
  int? _windowStartMicros;
  int _frameCount = 0;

  int get fps => _fps;
  int get droppedFrames => _droppedFrames;

  /// Records a frame that finished at [frameTimeMicros].
  void onFrame(int frameTimeMicros) {
    final last = _lastFrameMicros;
    if (last != null) {
      final deltaMs = (frameTimeMicros - last) ~/ 1000;
      if (deltaMs > slowFrameThresholdMs) {
        _droppedFrames += 1;
      }
    }
    _lastFrameMicros = frameTimeMicros;
    _windowStartMicros ??= frameTimeMicros;
    _frameCount += 1;
    final elapsed = frameTimeMicros - _windowStartMicros!;
    if (elapsed >= fpsWindowMicros) {
      _fps = _frameCount;
      _frameCount = 0;
      _windowStartMicros = frameTimeMicros;
    }
  }

  /// Clears the dropped-frame counter, matching "Reset Jank Counter".
  void resetJank() {
    _droppedFrames = 0;
  }
}
