import 'package:apptrace_flutter/src/feature/leaks/apptrace_feature_leaks.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LeakWatcher (ported from LeakWatcherTest.kt)', () {
    late int now;
    late LeakWatcher watcher;

    setUp(() {
      now = 1000;
      watcher = LeakWatcher(nowMillis: () => now, heapUsedMb: () => 42);
    });

    tearDown(() => watcher.dispose());

    test('plugin metadata matches Android and clear resets leaks', () {
      expect(LeaksStrings.pluginKey, 'leaks');
      expect(LeaksStrings.pluginLabel, 'Leaks');

      final retained = Object();
      watcher.watch(retained, name: 'Screen');
      now += watcher.checkDelay.inMilliseconds;
      watcher.checkNow();
      expect(watcher.leaks, isNotEmpty);

      watcher.clear();
      expect(watcher.leaks, isEmpty);
      expect(retained, isNotNull);
    });

    test('watch increments watchingCount', () {
      final before = watcher.watchingCount;
      final retained = Object();
      watcher.watch(retained, name: 'unit-test');
      expect(watcher.watchingCount, before + 1);
    });

    test('reachable object is reported only after the check delay', () {
      final retained = Object();
      watcher.watch(retained, name: 'Screen');

      now += 5999;
      watcher.checkNow();
      expect(watcher.leaks, isEmpty);

      now += 1;
      watcher.checkNow();
      expect(watcher.leaks, hasLength(1));
      expect(watcher.leaks.single.simpleName, 'Screen');
      expect(watcher.leaks.single.retainedMillis, 6000);
      expect(watcher.leaks.single.heapUsedMb, 42);
      expect(retained, isNotNull);
    });

    test('leak reports are capped at maxReports', () {
      final retained = <Object>[];
      for (var i = 0; i < LeakWatcher.maxReports + 5; i++) {
        final target = Object();
        retained.add(target);
        watcher.watch(target, name: 'Item$i');
      }
      now += watcher.checkDelay.inMilliseconds;
      watcher.checkNow();
      expect(watcher.leaks, hasLength(LeakWatcher.maxReports));
      expect(retained, hasLength(LeakWatcher.maxReports + 5));
    });
  });
}
