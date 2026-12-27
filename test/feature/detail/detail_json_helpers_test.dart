import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/detail/logic/detail_json_helpers.dart';

void main() {
  test('parseJsonIfValid handles valid and invalid payloads', () {
    expect(parseJsonIfValid(null), isNull);
    expect(parseJsonIfValid('hello'), isNull);
    expect(parseJsonIfValid('[invalid'), isNull);
    expect(parseJsonIfValid('{"key":"value"}'), isNotNull);
  });

  test('findAllMatchOffsets is case-insensitive and matches compact colon', () {
    const text = '{"name":"Alice","Name":"Bob"}';

    expect(findAllMatchOffsets(text, 'name'), hasLength(2));

    final compact = findAllMatchOffsets(text, '"name" : "Alice"');
    expect(compact, [1]);

    expect(findAllMatchOffsets(text, '   '), isEmpty);
  });

  test('collectContainerPaths respects maxPaths', () {
    final parsed = parseJsonIfValid('{"a":{"b":{"c":{"d":1}}}}');
    final limited = <String>[];

    collectContainerPaths(parsed, r'$', limited, maxPaths: 2);

    expect(limited, hasLength(2));
  });

  test('findSearchHighlights returns ranges for every match', () {
    final ranges = findSearchHighlights(
      'alpha beta alpha',
      'alpha',
      activeMatchIndex: 0,
    );

    expect(ranges, hasLength(2));
    expect(ranges.first.active, isTrue);
    expect(ranges.last.active, isFalse);
  });
}
