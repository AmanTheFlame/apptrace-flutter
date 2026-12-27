import 'package:flutter_test/flutter_test.dart';
import 'package:apptrace_flutter/src/feature/compose/recomposition_tracker.dart';

void main() {
  setUp(RecompositionTracker.clear);
  tearDown(RecompositionTracker.clear);

  test('record ignores blank names and trims whitespace', () {
    RecompositionTracker.record('');
    RecompositionTracker.record('   ');
    RecompositionTracker.record('  ProductCard  ', tag: '  Home  ');

    final entries = RecompositionTracker.entries.value;
    expect(entries.length, 1);
    expect(entries.first.name, 'ProductCard');
    expect(entries.first.tag, 'Home');
    expect(entries.first.count, 1);
    expect(entries.first.stability, RecompositionStability.stable);
  });

  test('record rapid burst marks composable unstable and sorts first', () {
    RecompositionTracker.record('StaticHeader', tag: 'Top');
    for (var i = 0; i < 25; i++) {
      RecompositionTracker.record('HotList', tag: 'Feed');
    }

    final entries = RecompositionTracker.entries.value;
    expect(entries.length, 2);
    expect(entries[0].name, 'HotList');
    expect(entries[0].count, 25);
    expect(entries[0].stability, RecompositionStability.unstable);
    expect(entries[0].ratePerSecond >= 5, isTrue);

    expect(entries[1].name, 'StaticHeader');
    expect(entries[1].count, 1);
    expect(entries[1].stability, RecompositionStability.stable);
  });

  test('clear removes all entries', () {
    RecompositionTracker.record('CardA');
    RecompositionTracker.record('CardB');
    expect(RecompositionTracker.entries.value.length, 2);

    RecompositionTracker.clear();
    expect(RecompositionTracker.entries.value.isEmpty, isTrue);
  });
}
