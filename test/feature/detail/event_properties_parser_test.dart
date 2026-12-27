import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/detail/logic/event_properties_parser.dart';

void main() {
  test('parses an Android Bundle string', () {
    final props = parseEventProperties(
      'Bundle[{item_id=sku_42, currency=USD, value=19.99}]',
    );

    expect(props, [
      ('item_id', 'sku_42'),
      ('currency', 'USD'),
      ('value', '19.99'),
    ]);
  });

  test('parses multi-line key-value properties', () {
    final props = parseEventProperties(
      'screen=Home\nuser_tier=pro\nretry_count=2',
    );

    expect(props, [
      ('screen', 'Home'),
      ('user_tier', 'pro'),
      ('retry_count', '2'),
    ]);
  });

  test('returns empty for plain text, stack traces, empty bundles, and null', () {
    expect(parseEventProperties('User tapped checkout button'), isEmpty);
    expect(
      parseEventProperties(
        'at com.example.MainActivity.onCreate(MainActivity.kt:12)',
      ),
      isEmpty,
    );
    expect(parseEventProperties('Bundle[{}]'), isEmpty);
    expect(parseEventProperties(null), isEmpty);
  });
}
