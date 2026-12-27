import 'dart:ui' show FramePhase, FrameTiming;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'profiler_metrics.dart';

class ProfilerState {
  final int fps;
  final int droppedFrames;

  const ProfilerState({this.fps = 60, this.droppedFrames = 0});
}

final profilerNotifierProvider =
    NotifierProvider<ProfilerNotifier, ProfilerState>(ProfilerNotifier.new);

/// Samples frame timings while the Profiler tab is mounted.
class ProfilerNotifier extends Notifier<ProfilerState> {
  FrameMetricsTracker _tracker = FrameMetricsTracker();
  bool _running = false;

  @override
  ProfilerState build() {
    ref.onDispose(stop);
    return const ProfilerState();
  }

  /// Starts sampling. Calling it again while running is a no-op.
  void start() {
    if (_running) return;
    _running = true;
    _tracker = FrameMetricsTracker();
    SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  void stop() {
    if (!_running) return;
    _running = false;
    SchedulerBinding.instance.removeTimingsCallback(_onTimings);
  }

  void resetJank() {
    _tracker.resetJank();
    state = ProfilerState(fps: _tracker.fps, droppedFrames: 0);
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      _tracker.onFrame(timing.timestampInMicroseconds(FramePhase.buildStart));
    }
    if (state.fps != _tracker.fps ||
        state.droppedFrames != _tracker.droppedFrames) {
      state = ProfilerState(
        fps: _tracker.fps,
        droppedFrames: _tracker.droppedFrames,
      );
    }
  }
}
