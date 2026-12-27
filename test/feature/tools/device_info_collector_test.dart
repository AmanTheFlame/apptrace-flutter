import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/devtools/tools/device_info_collector.dart';

void main() {
  group('normalizeDeeplink', () {
    test('returns null for blank or scheme-less input', () {
      expect(DeviceInfoCollector.normalizeDeeplink(''), isNull);
      expect(DeviceInfoCollector.normalizeDeeplink('   '), isNull);
      expect(DeviceInfoCollector.normalizeDeeplink('/product/42'), isNull);
    });

    test('trims surrounding whitespace', () {
      expect(
        DeviceInfoCollector.normalizeDeeplink('  myapp://product/42  '),
        'myapp://product/42',
      );
    });

    test('keeps a well-formed https link unchanged', () {
      expect(
        DeviceInfoCollector.normalizeDeeplink('https://example.com/open'),
        'https://example.com/open',
      );
    });
  });

  test('report text starts with the device report heading and entries', () {
    const snapshot = DeviceEnvSnapshot(
      entries: [('Package', 'com.example.app'), ('Android', '15 (API 35)')],
    );

    final report = snapshot.toReportText();

    expect(report, startsWith('## AppTrace Device Report'));
    expect(report, contains('- **Package:** com.example.app'));
    expect(report, contains('- **Android:** 15 (API 35)'));
  });
}
