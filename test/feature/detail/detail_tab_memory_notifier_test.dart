import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/detail/mvi/detail_tab_memory_notifier.dart';

void main() {
  test('remembers the selected tab per network log and event', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final notifier = container.read(detailTabMemoryProvider.notifier);

    notifier.rememberNetworkTab('log-1', 3);
    notifier.rememberEventTab('ev-1', 1);

    final state = container.read(detailTabMemoryProvider);
    expect(state.networkDetailTabs['log-1'], 3);
    expect(state.networkDetailTabs['log-2'], isNull);
    expect(state.eventDetailTabs['ev-1'], 1);
  });
}
