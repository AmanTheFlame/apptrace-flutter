/// English strings for the Compose recomposition tab.
abstract final class ComposeStrings {
  static const String tabLabel = 'Compose';
  static const String filterAll = 'All';
  static const String searchHint = 'Filter by composable name…';
  static const String clear = 'Clear';
  static const String cancel = 'Cancel';
  static const String emptyTitle = 'No Recompositions Tracked';
  static const String emptySubtitle =
      'Call AppTraceCompose.track("ScreenName") inside a composable to measure recompositions and stability.';
  static const String clearTitle = 'Clear recompositions?';
  static const String copyDetails = 'Copy Details';
  static const String defaultTag = 'Compose';
  static const String tagLabel = 'Tag';
  static const String recompositionsLabel = 'Recompositions';
  static const String rateLabel = 'Rate';
  static const String averageIntervalLabel = 'Average Interval';
  static const String firstSeenLabel = 'First Seen';
  static const String lastSeenLabel = 'Last Seen';

  static String clearMessage(int count) =>
      'This will reset recomposition counts for all $count tracked composables.';

  static String trackedCount(int count) => '$count composables tracked';

  static String unstableCount(int count) => '$count unstable';

  static String totalRecompositions(int count) =>
      'Total recompositions: ${count}x';

  static String copied(String label) => '$label copied';
}
