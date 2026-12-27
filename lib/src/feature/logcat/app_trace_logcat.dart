import 'package:flutter/foundation.dart';

import 'logcat_buffer.dart';
import 'logcat_entry.dart';
import 'logcat_parser.dart';

/// Captures Logcat-style output for the Logcat tab. Flutter has no system
/// logcat, so app output is captured by wrapping the global [debugPrint].
abstract final class AppTraceLogcat {
  static final LogcatBuffer buffer = LogcatBuffer();
  static bool _installed = false;
  static int _nextId = 1;

  /// Idempotent. Wraps [debugPrint] so each printed line is parsed into
  /// [buffer] and the original callback still runs.
  static void install() {
    if (_installed) return;
    _installed = true;
    final original = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) _capture(message);
      original(message, wrapWidth: wrapWidth);
    };
  }

  /// Appends an explicit entry without printing it.
  static void log(
    String message, {
    String tag = 'Logcat',
    String level = 'D',
  }) {
    final now = DateTime.now();
    final date = '${_two(now.month)}-${_two(now.day)}';
    final time = '${_two(now.hour)}:${_two(now.minute)}:${_two(now.second)}'
        '.${now.millisecond.toString().padLeft(3, '0')}';
    buffer.add(
      LogcatEntry(
        id: _nextId++,
        timestamp: time,
        level: level,
        tag: tag,
        message: message,
        raw: '$date $time $level/$tag: $message',
      ),
    );
  }

  static void _capture(String message) {
    for (final line in message.split('\n')) {
      final entry = LogcatParser.parseLine(id: _nextId++, line: line);
      if (entry != null) buffer.add(entry);
    }
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
