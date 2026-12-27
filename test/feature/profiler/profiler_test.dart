import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/profiler/apptrace_feature_profiler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Profiler metadata (ported from ProfilerPluginTest.kt)', () {
    test('exposes expected key, label, and description', () {
      expect(ProfilerStrings.pluginKey, 'profiler');
      expect(ProfilerStrings.pluginLabel, 'Profiler');
      expect(ProfilerStrings.pluginDescription.trim(), isNotEmpty);
    });
  });

  group('FrameMetricsTracker', () {
    test('counts a frame gap above 20 ms as slow, but not exactly 20 ms', () {
      final tracker = FrameMetricsTracker();
      tracker.onFrame(0);
      tracker.onFrame(21000);
      expect(tracker.droppedFrames, 1);

      tracker.onFrame(41000);
      expect(tracker.droppedFrames, 1);
    });

    test('computes FPS as frames counted within a one-second window', () {
      final tracker = FrameMetricsTracker();
      for (var i = 0; i < 64; i++) {
        tracker.onFrame(i * 16000);
      }
      expect(tracker.fps, 64);
    });

    test('resetJank clears dropped frames without changing FPS', () {
      final tracker = FrameMetricsTracker();
      for (var i = 0; i < 64; i++) {
        tracker.onFrame(i * 16000);
      }
      tracker.onFrame(64 * 16000 + 50000);
      expect(tracker.droppedFrames, 1);
      final fps = tracker.fps;

      tracker.resetJank();
      expect(tracker.droppedFrames, 0);
      expect(tracker.fps, fps);
    });
  });

  group('ProfilerTab', () {
    testWidgets('shows Android labels and placeholders for unsupported metrics', (
      tester,
    ) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: ProfilerTab(
                palette: AppTracePalette.light,
                searchVisible: false,
                clearTrigger: 0,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Frame Rate'), findsOneWidget);
      expect(find.text('60 FPS'), findsOneWidget);
      expect(find.text('JVM Heap Memory'), findsOneWidget);
      expect(find.text('Native Heap Memory'), findsOneWidget);
      expect(find.text('Active Threads'), findsOneWidget);
      expect(find.text('—'), findsNWidgets(3));
      expect(find.text('Reset Jank Counter'), findsOneWidget);
    });
  });
}
