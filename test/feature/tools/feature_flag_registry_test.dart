import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/devtools/tools/feature_flag_registry.dart';

void main() {
  setUp(FeatureFlagRegistry.clearAll);
  tearDown(FeatureFlagRegistry.clearAll);

  test('registerAll exposes booleans and strings with their types', () {
    FeatureFlagRegistry.registerAll(const {
      'dark_checkout': true,
      'beta_banner': false,
      'api_env': 'staging',
      'max_retries': 3,
    });

    final flags = FeatureFlagRegistry.flags;
    expect(flags, hasLength(4));
    expect(
      flags.firstWhere((f) => f.key == 'dark_checkout').isBoolean,
      isTrue,
    );
    expect(FeatureFlagRegistry.getBoolean('dark_checkout', fallback: false), isTrue);
    expect(FeatureFlagRegistry.getBoolean('beta_banner', fallback: true), isFalse);
    expect(flags.firstWhere((f) => f.key == 'api_env').isBoolean, isFalse);
    expect(FeatureFlagRegistry.getString('max_retries', fallback: ''), '3');
  });

  test('registerAll keeps an existing override', () {
    FeatureFlagRegistry.registerBoolean('new_ui', defaultValue: false);
    FeatureFlagRegistry.setOverride('new_ui', 'true');

    FeatureFlagRegistry.registerAll(const {'new_ui': false});

    final entry = FeatureFlagRegistry.flags.firstWhere((f) => f.key == 'new_ui');
    expect(entry.overrideValue, 'true');
    expect(entry.effectiveValue, 'true');
  });

  test('setOverride and clearOverride toggle the effective value', () {
    FeatureFlagRegistry.registerBoolean('new_ui', defaultValue: false);

    FeatureFlagRegistry.setOverride('new_ui', 'true');
    expect(FeatureFlagRegistry.getBoolean('new_ui', fallback: false), isTrue);

    FeatureFlagRegistry.clearOverride('new_ui');
    expect(FeatureFlagRegistry.getBoolean('new_ui', fallback: true), isFalse);
    expect(FeatureFlagRegistry.flags.single.isOverridden, isFalse);
  });
}
