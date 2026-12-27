import 'package:flutter_riverpod/flutter_riverpod.dart';

class DetailTabMemoryState {
  final Map<String, int> networkDetailTabs;
  final Map<String, int> eventDetailTabs;

  const DetailTabMemoryState({
    this.networkDetailTabs = const {},
    this.eventDetailTabs = const {},
  });
}

/// Keeps the selected tab per log/event so Back returns to the same tab.
final detailTabMemoryProvider =
    NotifierProvider<DetailTabMemoryNotifier, DetailTabMemoryState>(
      DetailTabMemoryNotifier.new,
    );

class DetailTabMemoryNotifier extends Notifier<DetailTabMemoryState> {
  @override
  DetailTabMemoryState build() => const DetailTabMemoryState();

  void rememberNetworkTab(String logId, int index) {
    state = DetailTabMemoryState(
      networkDetailTabs: {...state.networkDetailTabs, logId: index},
      eventDetailTabs: state.eventDetailTabs,
    );
  }

  void rememberEventTab(String eventId, int index) {
    state = DetailTabMemoryState(
      networkDetailTabs: state.networkDetailTabs,
      eventDetailTabs: {...state.eventDetailTabs, eventId: index},
    );
  }
}
