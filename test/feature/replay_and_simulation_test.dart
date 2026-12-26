import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/apptrace_flutter.dart';

void main() {
  group('ReplayEditSheet helpers', () {
    test('parseReplayHeaders handles whitespace, colons, and invalid lines', () {
      const raw = '''
Accept: application/json
X-Trace: abc:123:xyz
invalid-line-without-colon

  Content-Type : text/plain  
''';
      final parsed = parseReplayHeaders(raw);
      expect(parsed.length, 3);
      expect(parsed['Accept'], 'application/json');
      expect(parsed['X-Trace'], 'abc:123:xyz');
      expect(parsed['Content-Type'], 'text/plain');
    });

    test('isLargeReplayBody guards 32 KB inline editor threshold', () {
      expect(isLargeReplayBody(null), isFalse);
      expect(isLargeReplayBody('a' * maxInlineReplayBodyChars), isFalse);
      expect(isLargeReplayBody('a' * (maxInlineReplayBodyChars + 1)), isTrue);
    });
  });

  group('AppTraceDioInterceptor network simulation', () {
    setUp(() {
      AppTraceCore.clearAll();
      AppTraceCore.instance.settingsRepository.update(
        (s) => s.copyWith(networkSimulationMode: NetworkSimulationMode.none),
      );
    });

    tearDown(() {
      AppTraceCore.instance.settingsRepository.update(
        (s) => s.copyWith(networkSimulationMode: NetworkSimulationMode.none),
      );
    });

    test('offline mode rejects with simulated offline error', () async {
      final trace = AppTraceCore.instance;
      trace.settingsRepository.update(
        (s) => s.copyWith(networkSimulationMode: NetworkSimulationMode.offline),
      );
      final dio = Dio()..interceptors.add(AppTraceDioInterceptor(trace));

      await expectLater(
        () => dio.get<dynamic>('https://example.com/offline'),
        throwsA(isA<DioException>()),
      );
      expect(trace.store.logs.first.error, 'Simulated offline mode');
    });

    test('server500 mode resolves synthetic HTTP 500 response', () async {
      final trace = AppTraceCore.instance;
      trace.settingsRepository.update(
        (s) => s.copyWith(networkSimulationMode: NetworkSimulationMode.server500),
      );
      final dio = Dio()..interceptors.add(AppTraceDioInterceptor(trace));

      final res = await dio.get<dynamic>('https://example.com/boom');
      expect(res.statusCode, 500);
      expect(trace.store.logs.first.statusCode, 500);
    });
  });

  group('Widget tests', () {
    testWidgets('AppTraceRebuildMonitor records build count', (tester) async {
      WidgetRebuildTracker.clear();
      await tester.pumpWidget(
        const MaterialApp(
          home: AppTraceRebuildMonitor(
            name: 'TestCard',
            tag: 'Unit',
            child: Text('hello'),
          ),
        ),
      );
      expect(WidgetRebuildTracker.entries.length, 1);
      expect(WidgetRebuildTracker.entries.first.name, 'TestCard');
      expect(WidgetRebuildTracker.entries.first.count, 1);
    });

    testWidgets('Send cURL button stays disabled until valid cURL entered', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AppTraceCurlTab(
              palette: AppTracePalette.light,
              padding: EdgeInsets.all(16),
            ),
          ),
        ),
      );

      final btnFinder = find.widgetWithText(ElevatedButton, 'Send cURL');
      expect(tester.widget<ElevatedButton>(btnFinder).onPressed, isNull);

      await tester.enterText(
        find.byType(TextField),
        'curl https://api.example.com/v1/health',
      );
      await tester.pump();
      expect(tester.widget<ElevatedButton>(btnFinder).onPressed, isNotNull);
    });
  });
}
