import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/network_mock_logic.dart';
import 'package:apptrace_flutter/src/feature/detail/mvi/network_detail_notifier.dart';

void main() {
  final sampleLog = NetworkLog(
    id: 'n1',
    method: 'GET',
    url: 'https://api.example.com/v1/products?limit=20',
    requestTime: DateTime(2024),
    statusCode: 200,
    responseHeaders: const {'Content-Type': 'application/json'},
    responseBody: '{"items":[]}',
  );

  late ProviderContainer container;
  late NetworkDetailNotifier notifier;

  setUp(() {
    container = ProviderContainer();
    container.listen(networkDetailProvider, (_, _) {});
    notifier = container.read(networkDetailProvider.notifier);
  });

  tearDown(() => container.dispose());

  test('search toggle clears query when hidden', () {
    notifier.toggleSearch();
    expect(container.read(networkDetailProvider).showSearch, isTrue);

    notifier.updateSearchQuery('token');
    expect(container.read(networkDetailProvider).searchQuery, 'token');

    notifier.toggleSearch();
    expect(container.read(networkDetailProvider).showSearch, isFalse);
    expect(container.read(networkDetailProvider).searchQuery, '');
  });

  test('share sheet opens and dismisses', () {
    notifier.openShareSheet();
    expect(container.read(networkDetailProvider).showShareSheet, isTrue);

    notifier.dismissShareSheet();
    expect(container.read(networkDetailProvider).showShareSheet, isFalse);
  });

  test('mocksForEndpoint matches the endpoint path and counts active mocks', () {
    const match = MockRule(
      id: 'm1',
      method: 'GET',
      pathPattern: '/v1/products',
      statusCode: 200,
    );
    const other = MockRule(
      id: 'm2',
      method: 'GET',
      pathPattern: '/v1/users',
      statusCode: 200,
      enabled: false,
    );

    expect(mocksForEndpoint(sampleLog, [match, other]), [match]);
    expect(endpointPathFor(sampleLog), '/v1/products');
    expect(activeMockCount([match, other]), 1);
  });

  test('createMockFromResponse builds a normalized draft', () {
    notifier.createMockFromResponse(sampleLog);
    final draft = container.read(networkDetailProvider).pendingMockDraft!;

    expect(draft.method, 'GET');
    expect(draft.pathPattern, '/v1/products');
    expect(draft.statusCode, 200);
    expect(draft.responseBody, '{"items":[]}');
    expect(draft.responseHeaders['content-type'], 'application/json');
  });
}
