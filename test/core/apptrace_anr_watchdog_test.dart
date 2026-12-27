import 'package:apptrace_flutter/src/data/service/watchdog/apptrace_anr_watchdog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('threshold is clamped to at least one second', () {
    expect(AppTraceAnrWatchdog.clampThresholdMs(0), 1000);
    expect(AppTraceAnrWatchdog.clampThresholdMs(250), 1000);
    expect(AppTraceAnrWatchdog.clampThresholdMs(4500), 4500);
  });

  test('minute setting is clamped to at least one minute', () {
    expect(AppTraceAnrWatchdog.thresholdMsFromMinutes(0), 60000);
    expect(AppTraceAnrWatchdog.thresholdMsFromMinutes(3), 180000);
  });

  test('reports a single stall while the UI isolate is blocked', () async {
    final reports = <int>[];
    final watchdog = AppTraceAnrWatchdog(
      thresholdMsProvider: () => 1000,
      onAnr: reports.add,
    );
    await watchdog.start();
    await Future<void>.delayed(const Duration(milliseconds: 100));

    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsedMilliseconds < 2500) {
      // Busy-wait to block the UI isolate's event loop.
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    await watchdog.stop();

    expect(reports, [1000]);
  });

  test('does not report when the UI isolate stays responsive', () async {
    final reports = <int>[];
    final watchdog = AppTraceAnrWatchdog(
      thresholdMsProvider: () => 1000,
      onAnr: reports.add,
    );
    await watchdog.start();
    await Future<void>.delayed(const Duration(milliseconds: 2500));
    await watchdog.stop();

    expect(reports, isEmpty);
    expect(watchdog.isRunning, isFalse);
  });

  test('start is idempotent and stop releases the isolate port', () async {
    final watchdog = AppTraceAnrWatchdog(
      thresholdMsProvider: () => 1000,
      onAnr: (_) {},
    );
    await watchdog.start();
    await watchdog.start();
    expect(watchdog.isRunning, isTrue);

    await watchdog.stop();
    expect(watchdog.isRunning, isFalse);
  });
}
