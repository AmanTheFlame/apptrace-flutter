import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/mock/mock_endpoint_grouping.dart';
import 'package:apptrace_flutter/src/feature/mock/mocks_tab_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

MockRule _rule({
  required String id,
  required String method,
  required String path,
  required bool enabled,
}) {
  return MockRule(
    id: id,
    enabled: enabled,
    method: method,
    pathPattern: path,
    statusCode: 200,
    responseBody: '{}',
  );
}

void main() {
  final r1 = _rule(id: '1', method: 'GET', path: '/v1/Users', enabled: true);
  final r2 = _rule(id: '2', method: 'POST', path: '/v1/users', enabled: false);
  final r3 = _rule(id: '3', method: 'GET', path: '/v1/orders', enabled: true);

  group('endpoint grouping (MocksViewModelTest port)', () {
    test('groups rules by normalized path regardless of method', () {
      final groups = groupRulesByEndpoint([r1, r2, r3]);

      expect(groups.length, 2);
      expect(groups.values.first.length, 2);
      expect(groups.values.last.length, 1);
      expect(activeMockCount([r1, r2, r3]), 2);
    });

    test('normalizes trailing slashes and whitespace', () {
      expect(normalizeEndpointKey(' /v1/users/ '), '/v1/users');
    });
  });

  group('MocksActions (MocksViewModelTest port)', () {
    test('dispatches toggle then delete with the rule ids', () {
      final toggled = <String>[];
      final deleted = <String>[];
      final actions = MocksActions(
        onToggle: toggled.add,
        onDelete: deleted.add,
      );

      actions.onEvent(const ToggleRuleEvent('1'));
      actions.onEvent(const DeleteRuleEvent('2'));

      expect(toggled, ['1']);
      expect(deleted, ['2']);
    });
  });

  group('MocksTabNotifier selection', () {
    test('pruneStale drops ids that no longer exist', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(mocksTabProvider.notifier);

      notifier.toggleSelection('1');
      notifier.toggleSelection('gone');
      notifier.pruneStale({'1', '2'});

      expect(container.read(mocksTabProvider).selectedIds, {'1'});
    });

    test('toggleSelectAll selects all, then clears when all are selected', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(mocksTabProvider.notifier);
      const all = {'1', '2', '3'};

      notifier.toggleSelectAll(all);
      expect(container.read(mocksTabProvider).selectedIds, all);

      notifier.toggleSelectAll(all);
      expect(container.read(mocksTabProvider).selectedIds, isEmpty);
    });
  });
}
