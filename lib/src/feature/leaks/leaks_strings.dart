/// Strings for the Leaks tab, copied verbatim from apptrace-android.
abstract final class LeaksStrings {
  static const String pluginKey = 'leaks';
  static const String pluginLabel = 'Leaks';
  static const String pluginDescription =
      'Detects destroyed Activities retained in memory after GC.';

  static const String checkNow = 'Check Now';
  static const String clear = 'Clear';
  static const String copy = 'Copy';
  static const String retained = 'RETAINED';
  static const String leakBadge = 'LEAK';
  static const String reportLabel = 'Leak Report';
  static const String summaryHeader = 'Memory Leak Detected';
  static const String emptyTitle = 'No Memory Leaks Detected';
  static const String emptySubtitle =
      'Destroyed Activities are watched automatically. Navigate around the app and tap Check Now anytime.';

  static const String defaultReason = 'Object destroyed';

  static String watchingTitle(int watchingCount, int leakCount) =>
      'Watching $watchingCount · $leakCount leaks';

  static String copied(String label) => '$label copied';
}
