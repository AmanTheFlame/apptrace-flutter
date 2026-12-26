import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:apptrace_flutter/apptrace_flutter.dart';

void main() {
  group('CurlParser', () {
    test('returns null for blank or URL-less input', () {
      expect(CurlParser.parse(''), isNull);
      expect(CurlParser.parse('   '), isNull);
      expect(CurlParser.parse("curl -H 'Accept: application/json'"), isNull);
    });

    test('parses headers, body, and defaults method to POST', () {
      const cmd = """
curl 'https://api.example.com/v1/items' \\
  -H 'Content-Type: application/json' \\
  -H "Authorization: Bearer token-123" \\
  --data-raw '{"name":"widget"}'
""";
      final parsed = CurlParser.parse(cmd);
      expect(parsed, isNotNull);
      expect(parsed!.method, 'POST');
      expect(parsed.url, 'https://api.example.com/v1/items');
      expect(parsed.headers['Content-Type'], 'application/json');
      expect(parsed.headers['Authorization'], 'Bearer token-123');
      expect(parsed.body, '{"name":"widget"}');
    });

    test('respects explicit method without body', () {
      final parsed = CurlParser.parse(
        'curl -X DELETE https://api.example.com/v1/items/42 -H "X-Key: val:1"',
      );
      expect(parsed, isNotNull);
      expect(parsed!.method, 'DELETE');
      expect(parsed.headers['X-Key'], 'val:1');
      expect(parsed.body, isNull);
    });
  });

  group('NetworkReplayClient', () {
    test('sanitizes redacted and hop-by-hop headers', () {
      final clean = NetworkReplayClient.sanitizeReplayHeaders({
        'Authorization': '••••••',
        'Host': 'api.example.com',
        'Content-Length': '12',
        'X-Custom': 'abc',
      });
      expect(clean, {'X-Custom': 'abc'});
    });

    test('replays request through client override and returns summary', () async {
      final mockClient = MockClient(
        (req) async => http.Response('{"ok":true}', 201),
      );
      final result = await NetworkReplayClient.replay(
        method: 'POST',
        url: 'https://api.example.com/create',
        body: '{"name":"item"}',
        clientOverride: mockClient,
      );
      expect(result.isSuccess, isTrue);
      expect(result.statusCode, 201);
      expect(result.summary(), contains('201'));
    });
  });

  group('WidgetRebuildTracker', () {
    setUp(WidgetRebuildTracker.clear);

    test('counts rebuilds, sorts descending, and clears', () {
      WidgetRebuildTracker.record('Header', tag: 'Home');
      WidgetRebuildTracker.record('ProductCard', tag: 'Home');
      WidgetRebuildTracker.record('ProductCard', tag: 'Home');

      expect(WidgetRebuildTracker.entries.length, 2);
      expect(WidgetRebuildTracker.entries.first.name, 'ProductCard');
      expect(WidgetRebuildTracker.entries.first.count, 2);

      WidgetRebuildTracker.clear();
      expect(WidgetRebuildTracker.entries, isEmpty);
    });
  });

  group('FeatureFlagRegistry', () {
    setUp(FeatureFlagRegistry.clearAll);

    test('registers, overrides, and resets flags', () {
      FeatureFlagRegistry.registerBoolean('new_checkout', defaultValue: false);
      FeatureFlagRegistry.registerString('banner', defaultValue: 'Hi');
      expect(FeatureFlagRegistry.getBoolean('new_checkout', fallback: true), isFalse);
      expect(FeatureFlagRegistry.getString('banner', fallback: 'X'), 'Hi');

      FeatureFlagRegistry.setOverride('new_checkout', 'true');
      FeatureFlagRegistry.setOverride('banner', 'Promo');
      expect(FeatureFlagRegistry.getBoolean('new_checkout', fallback: false), isTrue);
      expect(FeatureFlagRegistry.getString('banner', fallback: 'X'), 'Promo');

      FeatureFlagRegistry.clearOverride('new_checkout');
      expect(FeatureFlagRegistry.getBoolean('new_checkout', fallback: true), isFalse);
    });
  });

  group('BackgroundJobsRegistry & BugSnapshotBuilder', () {
    setUp(BackgroundJobsRegistry.clear);

    test('upserts jobs and builds markdown snapshot with rebuilds', () {
      BackgroundJobsRegistry.record(
        BackgroundJobRecord(
          id: 'j1',
          name: 'SyncWorker',
          status: BackgroundJobStatus.running,
        ),
      );
      BackgroundJobsRegistry.record(
        BackgroundJobRecord(
          id: 'j1',
          name: 'SyncWorker',
          status: BackgroundJobStatus.failed,
          retryCount: 2,
          lastError: 'timeout',
        ),
      );
      expect(BackgroundJobsRegistry.jobs.length, 1);
      expect(BackgroundJobsRegistry.jobs.single.status, BackgroundJobStatus.failed);

      WidgetRebuildTracker.clear();
      WidgetRebuildTracker.record('CheckoutScreen');

      final md = BugSnapshotBuilder.buildMarkdown(
        deviceInfo: {'Platform': 'ios'},
        logs: [
          NetworkLog(
            id: 'l1',
            method: 'GET',
            url: 'https://api.example.com/v1/users',
            requestTime: DateTime.now(),
            statusCode: 500,
          ),
        ],
        events: [
          TraceEvent(
            id: 'e1',
            type: TraceEventType.crash,
            title: 'StateError',
            subtitle: 'Home',
            timestamp: DateTime.now(),
          ),
        ],
        rebuilds: WidgetRebuildTracker.entries,
        jobs: BackgroundJobsRegistry.jobs,
      );

      expect(md, contains('## AppTrace Device Report'));
      expect(md, contains('## Widget Rebuild Hotspots'));
      expect(md, contains('CheckoutScreen'));
      expect(md, contains('[FAILED] SyncWorker (retries: 2) — timeout'));
    });
  });

  group('NetworkSimulationMode', () {
    test('copyWith updates simulation mode', () {
      const base = AppTraceSettings();
      expect(base.networkSimulationMode, NetworkSimulationMode.none);
      final updated = base.copyWith(
        networkSimulationMode: NetworkSimulationMode.offline,
      );
      expect(updated.networkSimulationMode.failOffline, isTrue);
    });
  });
}
