import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_strings.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/state/lifecycle_notifier.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/app_trace_lifecycle_navigator_observer.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_tracker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Clock whose time is moved by the test.
class _FakeClock {
  DateTime now = DateTime(2024, 1, 1, 10);

  DateTime call() => now;

  void advance(Duration duration) => now = now.add(duration);
}

void main() {
  group('LifecycleTracker.recordScreen', () {
    test('captures a Compose-style screen with screen kind', () {
      final tracker = LifecycleTracker();
      tracker.recordScreen(
        name: 'com.example.ui.HomeScreen',
        event: 'resumed',
        durationMs: 120,
      );
      final entry = tracker.entries.value.first;
      expect(entry.activityName, 'HomeScreen');
      expect(entry.fullName, 'com.example.ui.HomeScreen');
      expect(entry.event, 'RESUMED');
      expect(entry.durationMs, 120);
      expect(entry.kind, LifecycleKind.screen);
      tracker.clear();
      expect(tracker.entries.value, isEmpty);
    });
  });

  group('LifecycleTracker app transitions', () {
    test('measures foreground duration between resumed and inactive', () {
      final clock = _FakeClock();
      final tracker = LifecycleTracker(clock: clock.call);
      tracker.onAppCreated();
      clock.advance(const Duration(milliseconds: 250));
      tracker.onAppLifecycleState(AppLifecycleState.inactive);

      final events = tracker.entries.value.map((e) => e.event).toList();
      expect(events, ['PAUSED', 'RESUMED', 'CREATED']);
      expect(tracker.entries.value.first.durationMs, 250);
    });

    test('emits STOPPED and DESTROYED once', () {
      final tracker = LifecycleTracker(clock: _FakeClock().call);
      tracker.onAppCreated();
      tracker.onAppLifecycleState(AppLifecycleState.paused);
      tracker.onAppLifecycleState(AppLifecycleState.hidden);
      tracker.onAppLifecycleState(AppLifecycleState.detached);
      tracker.onAppLifecycleState(AppLifecycleState.detached);

      final events = tracker.entries.value.map((e) => e.event).toList();
      expect(events.where((e) => e == 'STOPPED').length, 1);
      expect(events.where((e) => e == 'DESTROYED').length, 1);
    });
  });

  group('LifecycleTracker timeline bounds', () {
    test('keeps at most lifecycleMaxEntries newest entries first', () {
      final tracker = LifecycleTracker();
      for (var i = 0; i < lifecycleMaxEntries + 10; i++) {
        tracker.recordScreen(name: 'Screen$i');
      }
      final entries = tracker.entries.value;
      expect(entries.length, lifecycleMaxEntries);
      expect(entries.first.activityName, 'Screen${lifecycleMaxEntries + 9}');
    });
  });

  group('AppTraceLifecycleNavigatorObserver', () {
    test('push pauses the previous route and opens the new one', () {
      final tracker = LifecycleTracker(clock: _FakeClock().call);
      final observer = AppTraceLifecycleNavigatorObserver(tracker: tracker);
      final home = MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'com.example.Home'),
        builder: (_) => const SizedBox(),
      );
      final detail = MaterialPageRoute<void>(
        settings: const RouteSettings(name: 'com.example.Detail'),
        builder: (_) => const SizedBox(),
      );

      observer.didPush(home, null);
      observer.didPush(detail, home);
      final pairs = tracker.entries.value
          .map((e) => '${e.activityName}:${e.event}')
          .toList()
          .reversed
          .toList();
      expect(pairs, [
        'Home:CREATED',
        'Home:RESUMED',
        'Home:PAUSED',
        'Detail:CREATED',
        'Detail:RESUMED',
      ]);
    });
  });

  group('lifecycleNotifierProvider', () {
    late LifecycleTracker tracker;
    late ProviderContainer container;

    setUp(() {
      tracker = LifecycleTracker();
      container = ProviderContainer(
        overrides: [lifecycleTrackerProvider.overrideWithValue(tracker)],
      );
      container.listen(lifecycleNotifierProvider, (_, _) {});
      tracker
        ..recordScreen(name: 'com.example.HomeScreen', event: 'RESUMED')
        ..recordScreen(name: 'com.example.CartScreen', event: 'PAUSED')
        ..recordScreen(name: 'com.example.HomeScreen', event: 'DESTROYED');
    });

    tearDown(() => container.dispose());

    LifecycleNotifier notifier() =>
        container.read(lifecycleNotifierProvider.notifier);

    test('filters by event and search query together', () {
      notifier().selectEvent('RESUMED');
      expect(container.read(lifecycleNotifierProvider).visibleEvents.length, 1);

      notifier().selectEvent(lifecycleAllEvent);
      notifier().setQuery('  CART ');
      final visible = container.read(lifecycleNotifierProvider).visibleEvents;
      expect(visible.map((e) => e.activityName), ['CartScreen']);
    });

    test('clear empties the tracker and the visible state', () {
      notifier().clear();
      expect(container.read(lifecycleNotifierProvider).events, isEmpty);
      expect(tracker.entries.value, isEmpty);
    });

    test('groups repeated transitions of the same component', () {
      final groups = groupLifecycleEntries(tracker.entries.value);
      expect(
        groups['${LifecycleKind.screen}:com.example.HomeScreen']!.length,
        2,
      );
    });
  });

  group('LifecycleStrings', () {
    test('formats the clear message and copied feedback', () {
      expect(
        LifecycleStrings.english.clearMessage(3),
        'This will permanently remove all 3 captured Activity lifecycle events.',
      );
      expect(LifecycleStrings.english.copied('HomeScreen'), 'HomeScreen copied');
    });
  });
}
