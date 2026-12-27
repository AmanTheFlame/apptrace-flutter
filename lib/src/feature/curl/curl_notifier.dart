import 'package:apptrace_flutter/src/core/network/apptrace_core_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'curl_state.dart';

/// Sends a parsed cURL request. Overridable so tests avoid real HTTP.
typedef CurlReplay = Future<NetworkReplayResult> Function(
  ParsedCurlRequest request,
);

final curlReplayProvider = Provider<CurlReplay>(
  (ref) =>
      (request) => NetworkReplayClient.replay(
        method: request.method,
        url: request.url,
        headers: request.headers,
        body: request.body,
      ),
);

final curlNotifierProvider = NotifierProvider<CurlNotifier, CurlState>(
  CurlNotifier.new,
);

/// Holds cURL tab business logic: input updates and replaying the parsed
/// command into the Activity feed.
class CurlNotifier extends Notifier<CurlState> {
  @override
  CurlState build() => const CurlState();

  void updateInput(String value) {
    state = state.copyWith(input: value);
  }

  Future<void> send() async {
    final request = state.parsedCurl;
    if (request == null || state.isSending) return;
    state = state.copyWith(isSending: true);
    final result = await ref.read(curlReplayProvider)(request);
    state = state.copyWith(isSending: false, lastResult: result);
  }
}
