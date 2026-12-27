import 'logcat_entry.dart';
import 'logcat_parser.dart';

/// Level tab, search, and tag-grouping rules for the Logcat list. Port of the
/// filter block in Android `LogcatContent`.
abstract final class LogcatFilter {
  static List<LogcatEntry> apply({
    required List<LogcatEntry> entries,
    required String level,
    required String query,
  }) {
    final q = query.trim().toLowerCase();
    return entries.where((entry) {
      if (LogcatParser.isSystemNoise(entry)) return false;
      final levelOk = level == 'ALL' ||
          entry.level.toUpperCase() == level ||
          (level == 'E' && (entry.level == 'A' || entry.level == 'F'));
      final queryOk = q.isEmpty ||
          entry.tag.toLowerCase().contains(q) ||
          entry.message.toLowerCase().contains(q);
      return levelOk && queryOk;
    }).toList();
  }

  /// Groups entries by tag (blank tags become `Logcat`), keeping first-seen order.
  static List<MapEntry<String, List<LogcatEntry>>> groupByTag(
    List<LogcatEntry> entries,
  ) {
    final groups = <String, List<LogcatEntry>>{};
    for (final entry in entries) {
      final key = entry.tag.trim().isEmpty ? 'Logcat' : entry.tag;
      groups.putIfAbsent(key, () => []).add(entry);
    }
    return groups.entries.toList();
  }
}
