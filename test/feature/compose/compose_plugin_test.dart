import 'package:flutter_test/flutter_test.dart';
import 'package:apptrace_flutter/src/feature/compose/compose_plugin.dart';

void main() {
  test('plugin metadata matches expected spec', () {
    const plugin = ComposePlugin();
    expect(plugin.key, 'recomposition');
    expect(plugin.label, 'Compose');
    expect(plugin.supportsSearch, isTrue);
    expect(plugin.supportsClear, isTrue);
  });
}
