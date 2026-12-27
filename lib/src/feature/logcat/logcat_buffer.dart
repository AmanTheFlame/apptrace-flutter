import 'dart:async';

import 'logcat_entry.dart';
import 'logcat_parser.dart';

/// Bounded in-memory Logcat store, newest entry first. When full, the oldest
/// entry is evicted. Port of Android `LogcatBuffer`'s capacity semantics.
class LogcatBuffer {
  final int capacity;
  final StreamController<void> _changes = StreamController<void>.broadcast();
  List<LogcatEntry> _entries = const [];

  LogcatBuffer({this.capacity = LogcatParser.maxLines});

  List<LogcatEntry> get entries => _entries;

  Stream<void> get changes => _changes.stream;

  void add(LogcatEntry entry) {
    _entries = [
      entry,
      ..._entries.take(capacity - 1),
    ];
    _changes.add(null);
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries = const [];
    _changes.add(null);
  }
}
