import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/curl/curl_helpers.dart';

void main() {
  test('isValidCurlUrl accepts http and https only', () {
    expect(isValidCurlUrl(''), isFalse);
    expect(isValidCurlUrl('   '), isFalse);
    expect(isValidCurlUrl('api.example.com/users'), isFalse);
    expect(isValidCurlUrl('ftp://example.com'), isFalse);
    expect(isValidCurlUrl('http://localhost:8080/health'), isTrue);
    expect(isValidCurlUrl('https://api.example.com/v1/users'), isTrue);
  });

  test('parseCurlHeaders trims and preserves colons', () {
    final headers = parseCurlHeaders(
      'Authorization: Bearer abc:def\n'
      'bad-line\n'
      '  Accept : application/json',
    );
    expect(headers.length, 2);
    expect(headers['Authorization'], 'Bearer abc:def');
    expect(headers['Accept'], 'application/json');
  });
}
