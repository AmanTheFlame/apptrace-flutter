import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/core/network/apptrace_core_network.dart';
import 'package:apptrace_flutter/src/feature/curl/curl_notifier.dart';

void main() {
  test('send replays the parsed command and stores the result', () async {
    ParsedCurlRequest? replayed;
    final container = ProviderContainer(
      overrides: [
        curlReplayProvider.overrideWithValue((request) async {
          replayed = request;
          return const NetworkReplayResult(
            statusCode: 200,
            statusMessage: 'OK',
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(curlNotifierProvider.notifier);

    notifier.updateInput(
      "curl -X post https://api.example.com/items -H 'Accept: application/json' -d '{}'",
    );
    final sending = notifier.send();
    expect(container.read(curlNotifierProvider).isSending, isTrue);
    await sending;

    expect(replayed?.method, 'POST');
    expect(replayed?.url, 'https://api.example.com/items');
    expect(replayed?.headers, {'Accept': 'application/json'});
    expect(replayed?.body, '{}');
    final state = container.read(curlNotifierProvider);
    expect(state.isSending, isFalse);
    expect(state.lastResult?.summary(), 'Replayed: 200 OK (0ms)');
  });

  test('send does nothing when the input is not a valid http URL', () async {
    var calls = 0;
    final container = ProviderContainer(
      overrides: [
        curlReplayProvider.overrideWithValue((request) async {
          calls++;
          return const NetworkReplayResult(statusCode: 200);
        }),
      ],
    );
    addTearDown(container.dispose);
    final notifier = container.read(curlNotifierProvider.notifier);

    notifier.updateInput('curl ftp://example.com');
    await notifier.send();

    expect(calls, 0);
    expect(container.read(curlNotifierProvider).lastResult, isNull);
  });
}
