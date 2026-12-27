import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/detail/logic/replay_header_parser.dart';

void main() {
  test('parseHeaderLines handles colons, whitespace, and invalid lines', () {
    const raw = '''
Accept: application/json
X-Trace: abc:123:xyz
invalid-line-without-colon

  Content-Type : text/plain  
''';

    final parsed = parseHeaderLines(raw);

    expect(parsed, hasLength(3));
    expect(parsed['Accept'], 'application/json');
    expect(parsed['X-Trace'], 'abc:123:xyz');
    expect(parsed['Content-Type'], 'text/plain');
  });

  test('isLargeReplayBody flags bodies over the inline threshold', () {
    expect(isLargeReplayBody(null), isFalse);
    expect(
      isLargeReplayBody('a' * kMaxInlineReplayBodyChars),
      isFalse,
    );
    expect(
      isLargeReplayBody('a' * (kMaxInlineReplayBodyChars + 1)),
      isTrue,
    );
  });
}
