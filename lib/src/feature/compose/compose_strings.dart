import 'package:apptrace_flutter/src/domain/model/inspector_settings.dart';

/// Compose recomposition tab strings, with Bangla wording from `apptrace-android`'s `values-bn` where it matches.
class ComposeStrings {
  const ComposeStrings._({
    required this.tabLabel,
    required this.filterAll,
    required this.searchHint,
    required this.clear,
    required this.cancel,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.clearTitle,
    required this.copyDetails,
    required this.defaultTag,
    required this.tagLabel,
    required this.recompositionsLabel,
    required this.rateLabel,
    required this.averageIntervalLabel,
    required this.firstSeenLabel,
    required this.lastSeenLabel,
    required this.clearMessageTemplate,
    required this.trackedCountTemplate,
    required this.unstableCountTemplate,
    required this.totalRecompositionsTemplate,
    required this.copiedTemplate,
    required this.intervalValueTemplate,
    required this.averageIntervalMetaTemplate,
  });

  final String tabLabel;
  final String filterAll;
  final String searchHint;
  final String clear;
  final String cancel;
  final String emptyTitle;
  final String emptySubtitle;
  final String clearTitle;
  final String copyDetails;
  final String defaultTag;
  final String tagLabel;
  final String recompositionsLabel;
  final String rateLabel;
  final String averageIntervalLabel;
  final String firstSeenLabel;
  final String lastSeenLabel;
  final String clearMessageTemplate;
  final String trackedCountTemplate;
  final String unstableCountTemplate;
  final String totalRecompositionsTemplate;
  final String copiedTemplate;
  final String intervalValueTemplate;
  final String averageIntervalMetaTemplate;

  static const ComposeStrings english = ComposeStrings._(
    tabLabel: 'Compose',
    filterAll: 'All',
    searchHint: 'Filter by composable name…',
    clear: 'Clear',
    cancel: 'Cancel',
    emptyTitle: 'No Recompositions Tracked',
    emptySubtitle:
        'Call AppTraceCompose.track("ScreenName") inside a composable to measure recompositions and stability.',
    clearTitle: 'Clear recompositions?',
    copyDetails: 'Copy Details',
    defaultTag: 'Compose',
    tagLabel: 'Tag',
    recompositionsLabel: 'Recompositions',
    rateLabel: 'Rate',
    averageIntervalLabel: 'Average Interval',
    firstSeenLabel: 'First Seen',
    lastSeenLabel: 'Last Seen',
    clearMessageTemplate:
        'This will reset recomposition counts for all %s tracked composables.',
    trackedCountTemplate: '%s composables tracked',
    unstableCountTemplate: '%s unstable',
    totalRecompositionsTemplate: 'Total recompositions: %sx',
    copiedTemplate: '%s copied',
    intervalValueTemplate: '%s ms',
    averageIntervalMetaTemplate: 'avg %s ms',
  );

  static const ComposeStrings bangla = ComposeStrings._(
    tabLabel: 'Compose',
    filterAll: 'সব',
    searchHint: 'কম্পোজেবল নাম দিয়ে খুঁজুন…',
    clear: 'মুছুন',
    cancel: 'বাতিল',
    emptyTitle: 'কোনো রিকম্পোজিশন ট্র্যাক করা হয়নি',
    emptySubtitle:
        'রিকম্পোজিশন ও স্থিতিশীলতা মাপতে কম্পোজেবলের ভেতরে AppTraceCompose.track("ScreenName") কল করুন।',
    clearTitle: 'রিকম্পোজিশন মুছবেন?',
    copyDetails: 'বিস্তারিত কপি করুন',
    defaultTag: 'Compose',
    tagLabel: 'ট্যাগ',
    recompositionsLabel: 'রিকম্পোজিশন',
    rateLabel: 'হার',
    averageIntervalLabel: 'গড় বিরতি',
    firstSeenLabel: 'প্রথম দেখা',
    lastSeenLabel: 'শেষ দেখা',
    clearMessageTemplate:
        'এটি ট্র্যাক করা সব %s টি কম্পোজেবলের রিকম্পোজিশন গণনা শূন্য করবে।',
    trackedCountTemplate: '%s টি কম্পোজেবল ট্র্যাক করা হয়েছে',
    unstableCountTemplate: '%s টি অস্থিতিশীল',
    totalRecompositionsTemplate: 'মোট রিকম্পোজিশন: %sx',
    copiedTemplate: '%s কপি হয়েছে',
    intervalValueTemplate: '%s ms',
    averageIntervalMetaTemplate: 'গড় %s ms',
  );

  static ComposeStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String clearMessage(int count) =>
      clearMessageTemplate.replaceFirst('%s', '$count');

  String trackedCount(int count) =>
      trackedCountTemplate.replaceFirst('%s', '$count');

  String unstableCount(int count) =>
      unstableCountTemplate.replaceFirst('%s', '$count');

  String totalRecompositions(int count) =>
      totalRecompositionsTemplate.replaceFirst('%s', '$count');

  String copied(String label) => copiedTemplate.replaceFirst('%s', label);

  String intervalValue(int ms) =>
      intervalValueTemplate.replaceFirst('%s', '$ms');

  String averageIntervalMeta(int ms) =>
      averageIntervalMetaTemplate.replaceFirst('%s', '$ms');
}
