import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/mvi/event_detail_notifier.dart';

void main() {
  final event = TraceEvent(
    id: 'ev1',
    type: TraceEventType.crash,
    title: 'NullPointerException',
    subtitle: 'MainActivity',
    details: 'at MainActivity.kt:42',
    stackTrace: 'trace-text',
    timestamp: DateTime(2024),
  );

  test('loadEvent populates share state and exposes the stack trace', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(eventDetailProvider, (_, _) {});
    final notifier = container.read(eventDetailProvider.notifier);

    notifier.loadEvent(event);

    final state = container.read(eventDetailProvider);
    expect(state.canShare, isTrue);
    expect(state.shareText, contains('NullPointerException'));
    expect(notifier.stackTraceText, 'trace-text');
  });

  test('share sheet opens and dismisses for a loaded event', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(eventDetailProvider, (_, _) {});
    final notifier = container.read(eventDetailProvider.notifier);
    notifier.loadEvent(event);

    notifier.openShareSheet();
    expect(container.read(eventDetailProvider).showShareSheet, isTrue);

    notifier.dismissShareSheet();
    expect(container.read(eventDetailProvider).showShareSheet, isFalse);
  });
}
