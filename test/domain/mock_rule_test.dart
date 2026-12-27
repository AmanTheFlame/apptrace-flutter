import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults match Android: GET, empty JSON object, JSON content type only', () {
    const rule = MockRule(id: 'r1', pathPattern: '/users');

    expect(rule.method, 'GET');
    expect(rule.responseBody, '{}');
    expect(rule.responseHeaders, {'content-type': 'application/json'});
    expect(rule.matches('GET', 'https://api.test/users?page=2'), isTrue);
    expect(rule.matches('POST', 'https://api.test/users'), isFalse);
  });
}
