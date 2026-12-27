import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/mvi/feed_notifier.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_grouping.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';
import 'package:flutter_test/flutter_test.dart';

NetworkLog _log(
  String id,
  String method,
  String url,
  int ms, {
  int? status = 200,
  int? durationMs,
}) => NetworkLog(
  id: id,
  method: method,
  url: url,
  requestTime: DateTime.fromMillisecondsSinceEpoch(ms),
  responseTime: durationMs == null
      ? null
      : DateTime.fromMillisecondsSinceEpoch(ms + durationMs),
  statusCode: status,
);

TraceEvent _event(
  String id,
  TraceEventType type,
  String title,
  int ms, {
  String meta = '',
}) => TraceEvent(
  id: id,
  type: type,
  title: title,
  meta: meta,
  timestamp: DateTime.fromMillisecondsSinceEpoch(ms),
);

void main() {
  group('feed grouping and filters', () {
    test('groups network logs by method and normalized path', () {
      final items = <UnifiedFeedItem>[
        NetworkFeedItem(
          _log(
            '1',
            'GET',
            'https://api.example.com/v1/users?page=2',
            3000,
            durationMs: 120,
          ),
        ),
        NetworkFeedItem(
          _log(
            '2',
            'POST',
            'https://api.example.com/v1/users',
            2000,
            status: 500,
            durationMs: 300,
          ),
        ),
        NetworkFeedItem(
          _log(
            '3',
            'GET',
            'https://api.example.com/v1/users?page=1#top',
            1000,
            durationMs: 95,
          ),
        ),
      ];

      final groups = groupFeedItems(items);

      expect(groups.length, 2);
      expect(groups[0].badge, 'GET');
      expect(groups[0].title, '/v1/users');
      expect(groups[0].subtitle, 'Latest: 200 • 120 ms');
      expect(groups[0].items.length, 2);
      expect(groups[0].isGrouped, isTrue);
      expect(groups[0].isError, isFalse);
      expect(groups[1].badge, 'POST');
      expect(groups[1].items.length, 1);
      expect(groups[1].isGrouped, isFalse);
      expect(groups[1].isError, isTrue);
    });

    test('groups events, crashes, and ANRs separately', () {
      final items = <UnifiedFeedItem>[
        EventFeedItem(
          _event(
            'e1',
            TraceEventType.event,
            'screen_view',
            5000,
            meta: 'Firebase',
          ),
        ),
        EventFeedItem(
          _event('c1', TraceEventType.crash, 'NullPointerException', 4000),
        ),
        EventFeedItem(
          _event('a1', TraceEventType.anr, 'Main Thread Blocked', 3000),
        ),
        EventFeedItem(
          _event(
            'e2',
            TraceEventType.event,
            'screen_view',
            2000,
            meta: 'Firebase',
          ),
        ),
        EventFeedItem(
          _event('c2', TraceEventType.crash, 'NullPointerException', 1000),
        ),
      ];

      final groups = groupFeedItems(items);

      expect(groups.length, 3);
      expect(groups[0].badge, 'EVENT');
      expect(groups[0].items.length, 2);
      expect(groups[0].isError, isFalse);
      expect(groups[1].badge, 'CRASH');
      expect(groups[1].items.length, 2);
      expect(groups[1].isError, isTrue);
      expect(groups[2].badge, 'ANR');
      expect(groups[2].items.length, 1);
      expect(groups[2].isError, isTrue);
    });

    test('respects per-category grouping flags', () {
      final items = <UnifiedFeedItem>[
        NetworkFeedItem(
          _log('1', 'GET', 'https://api.example.com/v1/users?page=1', 3000),
        ),
        NetworkFeedItem(
          _log('2', 'GET', 'https://api.example.com/v1/users?page=2', 2000),
        ),
        EventFeedItem(_event('c1', TraceEventType.crash, 'NPE', 1500)),
        EventFeedItem(_event('c2', TraceEventType.crash, 'NPE', 1000)),
      ];

      final groups = groupFeedItems(items, groupCrashes: false);

      expect(groups.length, 3);
      expect(groups[0].isGrouped, isTrue);
      expect(groups[0].items.length, 2);
      expect(groups[1].isGrouped, isFalse);
      expect(groups[1].items.length, 1);
      expect(groups[2].isGrouped, isFalse);
      expect(groups[2].items.length, 1);
    });

    test('a single event source does not enable the source filter', () {
      final events = [
        _event('1', TraceEventType.event, 'a', 1, meta: 'Firebase Analytics'),
        _event('2', TraceEventType.event, 'b', 2, meta: 'Firebase Analytics'),
        _event('3', TraceEventType.crash, 'c', 3, meta: 'Main'),
      ];

      final counts = eventSourceCounts(events);

      expect(counts, {'Firebase Analytics': 2});
      expect(hasMultipleEventSources(counts), isFalse);
    });

    test('multiple event sources return counts and enable the filter', () {
      final events = [
        _event(
          '1',
          TraceEventType.event,
          'screen_view',
          1,
          meta: 'Firebase Analytics',
        ),
        _event('2', TraceEventType.event, 'checkout_tap', 2, meta: 'Mixpanel'),
        _event('3', TraceEventType.event, 'purchase', 3, meta: 'Mixpanel'),
        _event('4', TraceEventType.event, 'custom', 4),
      ];

      final counts = eventSourceCounts(events);

      expect(counts, {'Firebase Analytics': 1, 'Mixpanel': 2, 'Other': 1});
      expect(hasMultipleEventSources(counts), isTrue);
    });

    test('method count is case-insensitive and supports ALL', () {
      final logs = [
        _log('1', 'GET', 'https://api.example.com/a', 1),
        _log('2', 'post', 'https://api.example.com/b', 2),
      ];

      expect(feedMethodCount(logs, 'ALL'), 2);
      expect(feedMethodCount(logs, 'GET'), 1);
      expect(feedMethodCount(logs, 'POST'), 1);
      expect(feedMethodCount(logs, 'DELETE'), 0);
    });

    test(
      'filterFeedItemsBySource keeps only events from the chosen source',
      () {
        final items = <UnifiedFeedItem>[
          EventFeedItem(_event('1', TraceEventType.event, 'a', 1, meta: 'X')),
          EventFeedItem(_event('2', TraceEventType.event, 'b', 2, meta: 'Y')),
          EventFeedItem(_event('3', TraceEventType.crash, 'c', 3)),
        ];

        expect(filterFeedItemsBySource(items, 'X').map((i) => i.id).toList(), [
          '1',
        ]);
        expect(filterFeedItemsBySource(items, feedAllSources).length, 3);
      },
    );
  });
}
