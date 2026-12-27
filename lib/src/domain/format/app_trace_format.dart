import '../utils/string_extensions.dart';

const List<String> _weekdays = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Shared formatting helpers for durations, sizes, timestamps, and filenames.
/// Ports `core/format/AppTraceFormat.kt`.
abstract final class AppTraceFormat {
  /// `450 ms` below one second, otherwise `1.25 s`. Null renders as an em dash.
  static String duration(int? durationMs) {
    if (durationMs == null) return '—';
    if (durationMs < 1000) return '$durationMs ms';
    return '${(durationMs / 1000.0).toStringAsFixed(2)} s';
  }

  /// Human-readable byte size (`512 B`, `2.0 KB`, `1.50 MB`).
  static String bytes(int? size) {
    if (size == null || size <= 0) return '0 B';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) {
      return '${(size / 1024.0).toStringAsFixed(1)} KB';
    }
    return '${(size / (1024.0 * 1024.0)).toStringAsFixed(2)} MB';
  }

  /// Local clock time as `HH:mm:ss`.
  static String time(int epochMillis) {
    final t = _local(epochMillis);
    return '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';
  }

  /// Local timestamp as `Tue, 14 Nov 2023 22:13:20 UTC+00:00`-style text.
  static String fullDateTime(int epochMillis) {
    final t = _local(epochMillis);
    final weekday = _weekdays[t.weekday - 1];
    final month = _months[t.month - 1];
    return '$weekday, ${_two(t.day)} $month ${t.year} '
        '${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)} '
        '${_zone(t.timeZoneOffset)}';
  }

  /// Export-safe file name: `apptrace_<slug>_<epochMillis>.<extension>`.
  static String safeFilename(
    String prefix,
    String extension, {
    int? nowMillis,
  }) {
    final clean = prefix.safeFileSlug();
    final stamp = nowMillis ?? DateTime.now().millisecondsSinceEpoch;
    return 'apptrace_${clean}_$stamp.$extension';
  }

  static DateTime _local(int epochMillis) =>
      DateTime.fromMillisecondsSinceEpoch(epochMillis);

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String _zone(Duration offset) {
    final sign = offset.isNegative ? '-' : '+';
    final abs = offset.abs();
    return 'UTC$sign${_two(abs.inHours)}:${_two(abs.inMinutes.remainder(60))}';
  }
}
