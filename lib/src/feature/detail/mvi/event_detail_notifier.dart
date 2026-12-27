import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EventDetailState {
  final TraceEvent? event;
  final bool showShareSheet;

  const EventDetailState({this.event, this.showShareSheet = false});

  bool get canShare => event != null;

  String get shareText => event == null ? '' : eventShareText(event!);
}

final eventDetailProvider =
    NotifierProvider.autoDispose<EventDetailNotifier, EventDetailState>(
      EventDetailNotifier.new,
    );

class EventDetailNotifier extends AutoDisposeNotifier<EventDetailState> {
  @override
  EventDetailState build() => const EventDetailState();

  void loadEvent(TraceEvent event) => state = EventDetailState(event: event);

  void openShareSheet() => state = EventDetailState(
    event: state.event,
    showShareSheet: true,
  );

  void dismissShareSheet() => state = EventDetailState(event: state.event);

  String get stackTraceText => state.event?.stackTrace ?? '';
}

String eventShareText(TraceEvent event) => [
  event.title,
  event.subtitle,
  event.meta,
  event.formattedDetails ?? '',
  event.stackTrace ?? '',
].where((part) => part.isNotEmpty).join('\n\n');
