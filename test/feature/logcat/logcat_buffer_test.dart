import 'package:apptrace_flutter/src/feature/logcat/logcat_buffer.dart';
import 'package:apptrace_flutter/src/feature/logcat/logcat_entry.dart';
import 'package:flutter_test/flutter_test.dart';

LogcatEntry _entry(int id) => LogcatEntry(
      id: id,
      timestamp: '',
      level: 'D',
      tag: 'Logcat',
      message: 'message $id',
      raw: 'message $id',
    );

void main() {
  test('LogcatBuffer keeps newest entries first and evicts oldest at capacity',
      () {
    final buffer = LogcatBuffer(capacity: 3);
    for (var i = 1; i <= 5; i++) {
      buffer.add(_entry(i));
    }
    expect(buffer.entries.map((e) => e.id).toList(), [5, 4, 3]);
  });

  test('LogcatBuffer clear empties the buffer', () {
    final buffer = LogcatBuffer(capacity: 3)..add(_entry(1));
    buffer.clear();
    expect(buffer.entries, isEmpty);
  });
}
