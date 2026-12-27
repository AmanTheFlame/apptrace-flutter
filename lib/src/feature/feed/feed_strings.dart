import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Type-safe **English** / **Bangla** strings for the Activity feed.
class FeedStrings {
  final AppTraceLanguage language;
  final String statusError;
  final String badgeCrash;
  final String badgeAnr;
  final String badgeEvent;
  final String sourceOther;

  const FeedStrings._({
    required this.language,
    required this.statusError,
    required this.badgeCrash,
    required this.badgeAnr,
    required this.badgeEvent,
    required this.sourceOther,
  });

  static const FeedStrings english = FeedStrings._(
    language: AppTraceLanguage.english,
    statusError: 'ERR',
    badgeCrash: 'CRASH',
    badgeAnr: 'ANR',
    badgeEvent: 'EVENT',
    sourceOther: 'Other',
  );

  static const FeedStrings bangla = FeedStrings._(
    language: AppTraceLanguage.bangla,
    statusError: 'ত্রুটি',
    badgeCrash: 'ক্র্যাশ',
    badgeAnr: 'ANR',
    badgeEvent: 'ইভেন্ট',
    sourceOther: 'অন্যান্য',
  );

  String latestSummary(String value) =>
      _isBangla ? 'সর্বশেষ: $value' : 'Latest: $value';

  String deleteItemsTitle(int count) => _isBangla
      ? '$count টি আইটেম মুছে ফেলবেন?'
      : 'Delete $count ${count == 1 ? 'item' : 'items'}?';

  String deleteItemsMessage(int count) => _isBangla
      ? 'নির্বাচিত অ্যাক্টিভিটির $count টি এন্ট্রি স্থায়ীভাবে মুছে যাবে।'
      : 'This will permanently remove the selected activity ${count == 1 ? 'entry' : 'entries'}.';

  bool get _isBangla => language == AppTraceLanguage.bangla;

  static FeedStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }
}
