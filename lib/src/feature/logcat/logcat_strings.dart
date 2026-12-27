/// English copy for the Logcat tab, ported from `apptrace-android`'s
/// `apptrace_studio_logcat_*` and `apptrace_message_copied_format` resources.
abstract final class LogcatStrings {
  static const String searchHint = 'Filter by tag or message…';
  static const String emptyTitle = 'No Logcat Entries';
  static const String emptySubtitle =
      'Logs printed by this app (Log.d / i / w / e) will appear here live.';
  static const String clearTitle = 'Clear Logcat?';
  static const String clear = 'Clear';
  static const String copy = 'Copy';
  static const String fallbackTag = 'Logcat';

  static String clearMessage(int count) =>
      'This will remove all $count captured Logcat entries from the viewer.';

  static String copied(String label) => '$label copied';
}
