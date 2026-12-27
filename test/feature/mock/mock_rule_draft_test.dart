import 'package:apptrace_flutter/src/feature/mock/mock_rule_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockRuleDraft validation', () {
    MockRuleDraft draft({
      String path = '/api',
      String status = '200',
      String delay = '0',
    }) => MockRuleDraft(pathPattern: path, status: status, delay: delay);

    test('accepts status codes at the 100 and 599 bounds', () {
      expect(draft(status: '100').isValid, isTrue);
      expect(draft(status: '599').isValid, isTrue);
    });

    test('rejects status codes outside 100..599', () {
      expect(draft(status: '99').isValid, isFalse);
      expect(draft(status: '600').isValid, isFalse);
    });

    test('rejects a blank endpoint path', () {
      expect(draft(path: '   ').isValid, isFalse);
    });

    test('rejects a negative delay', () {
      expect(draft(delay: '-1').isValid, isFalse);
    });

    test('new drafts start disabled with a blank path', () {
      final fresh = MockRuleDraft.from(null);

      expect(fresh.enabled, isFalse);
      expect(fresh.pathPattern, isEmpty);
      expect(fresh.isValid, isFalse);
    });
  });

  group('MockRuleDraft body format', () {
    test('choosing Empty sets 204 and restores body and status on return', () {
      const body = '{"id": 7}';
      const original = MockRuleDraft(
        status: '418',
        body: body,
        lastNonEmptyBody: body,
        lastNonEmptyStatus: '418',
        pathPattern: '/api',
      );

      final empty = original.withFormat(MockBodyFormat.empty);
      expect(empty.body, isEmpty);
      expect(empty.status, '204');

      final restored = empty.withFormat(MockBodyFormat.json);
      expect(restored.body, body);
      expect(restored.status, '418');
    });
  });

  group('MockRuleDraft.toRule', () {
    test(
      'defaults content-type to application/json when no headers are set',
      () {
        final rule = const MockRuleDraft(pathPattern: '/api').toRule();

        expect(rule.responseHeaders, {'content-type': 'application/json'});
      },
    );

    test('normalizes header keys and clamps a negative delay to zero', () {
      final rule = const MockRuleDraft(
        pathPattern: '/api',
        delay: '-5',
        headers: [MockHeaderDraft(id: 0, key: ' X-Trace ', value: ' v ')],
      ).toRule();

      expect(rule.responseHeaders, {'x-trace': 'v'});
      expect(rule.delayMs, 0);
    });
  });
}
