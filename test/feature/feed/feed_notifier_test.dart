import 'package:apptrace_flutter/src/feature/feed/mvi/feed_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FeedNotifier', () {
    late ProviderContainer container;
    late FeedNotifier notifier;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
      notifier = container.read(feedNotifierProvider.notifier);
    });

    test('loadMore adds one page and clamps to the total count', () {
      expect(
        container.read(feedNotifierProvider).visibleCountFor(0),
        feedPageSize,
      );

      notifier.loadMore(0, 100);
      expect(
        container.read(feedNotifierProvider).visibleCountFor(0),
        feedPageSize * 2,
      );

      notifier.loadMore(0, 30);
      expect(container.read(feedNotifierProvider).visibleCountFor(0), 30);
    });

    test('resetPagination returns a page to the first page size', () {
      notifier.loadMore(1, 100);
      notifier.resetPagination(1);

      expect(
        container.read(feedNotifierProvider).visibleCountFor(1),
        feedPageSize,
      );
    });

    test(
      'toggleSelectAll selects the page, then clears when all are selected',
      () {
        const keys = {'log_1', 'ev_2'};

        notifier.toggleSelectAll(keys);
        expect(container.read(feedNotifierProvider).selectedKeys, keys);
        expect(container.read(feedNotifierProvider).inSelectionMode, isTrue);

        notifier.toggleSelectAll(keys);
        expect(container.read(feedNotifierProvider).selectedKeys, isEmpty);
      },
    );

    test('pruneSelection drops keys that no longer exist', () {
      notifier.toggleSelection('log_1');
      notifier.toggleSelection('log_2');

      notifier.pruneSelection({'log_2'});

      expect(container.read(feedNotifierProvider).selectedKeys, {'log_2'});
    });

    test('syncEventSource resets a source that disappeared', () {
      notifier.selectEventSource('Mixpanel');

      notifier.syncEventSource({'Firebase'});
      expect(
        container.read(feedNotifierProvider).activeEventSource,
        feedAllSources,
      );
    });
  });
}
