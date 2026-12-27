import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Database-tab and table-detail UI text in English and Bangla. Shared labels
/// such as "Clear" live in `AppTraceStrings` and are not repeated here.
class DbStrings {
  final AppTraceLanguage language;

  final String localDbTab;
  final String preferenceTab;
  final String prefsBadge;
  final String sqliteBadge;
  final String localDatabaseTitle;
  final String preferenceStoreTitle;
  final String refresh;
  final String noPreferencesTitle;
  final String noPreferencesSubtitle;
  final String noLocalTablesTitle;
  final String noLocalTablesSubtitle;

  final String searchKeysHint;
  final String filterRowsHint;
  final String tapKeyHint;
  final String tapRowHint;
  final String hideValues;
  final String revealValues;
  final String copyJson;
  final String noKeysStored;
  final String noRowsInTable;
  final String emptyTableSubtitle;
  final String noMatchingKeys;
  final String noMatchingRows;
  final String clearFilterSubtitle;

  const DbStrings._({
    required this.language,
    required this.localDbTab,
    required this.preferenceTab,
    required this.prefsBadge,
    required this.sqliteBadge,
    required this.localDatabaseTitle,
    required this.preferenceStoreTitle,
    required this.refresh,
    required this.noPreferencesTitle,
    required this.noPreferencesSubtitle,
    required this.noLocalTablesTitle,
    required this.noLocalTablesSubtitle,
    required this.searchKeysHint,
    required this.filterRowsHint,
    required this.tapKeyHint,
    required this.tapRowHint,
    required this.hideValues,
    required this.revealValues,
    required this.copyJson,
    required this.noKeysStored,
    required this.noRowsInTable,
    required this.emptyTableSubtitle,
    required this.noMatchingKeys,
    required this.noMatchingRows,
    required this.clearFilterSubtitle,
  });

  static const DbStrings english = DbStrings._(
    language: AppTraceLanguage.english,
    localDbTab: 'Local DB',
    preferenceTab: 'Preference',
    prefsBadge: 'Prefs',
    sqliteBadge: 'SQLite',
    localDatabaseTitle: 'Local Database',
    preferenceStoreTitle: 'SharedPreferences / DataStore',
    refresh: 'Refresh',
    noPreferencesTitle: 'No preferences found',
    noPreferencesSubtitle:
        'No readable SharedPreferences, DataStore, or secure preference entries found yet.',
    noLocalTablesTitle: 'No local DB tables registered yet.',
    noLocalTablesSubtitle:
        'No readable SQLite or Room tables found yet. Tap Refresh or call AppTrace.registerDbTable(…).',
    searchKeysHint: 'Search keys or values...',
    filterRowsHint: 'Filter rows...',
    tapKeyHint: 'Tap any key to expand or copy value',
    tapRowHint: 'Tap any row to expand or copy',
    hideValues: 'Hide values',
    revealValues: 'Reveal values',
    copyJson: 'Copy JSON',
    noKeysStored: 'No keys stored',
    noRowsInTable: 'No rows in table',
    emptyTableSubtitle: 'This table is currently empty.',
    noMatchingKeys: 'No matching keys',
    noMatchingRows: 'No matching rows',
    clearFilterSubtitle: 'Try clearing your search filter.',
  );

  static const DbStrings bangla = DbStrings._(
    language: AppTraceLanguage.bangla,
    localDbTab: 'লোকাল DB',
    preferenceTab: 'প্রেফারেন্স',
    prefsBadge: 'প্রেফ',
    sqliteBadge: 'SQLite',
    localDatabaseTitle: 'লোকাল ডেটাবেস',
    preferenceStoreTitle: 'SharedPreferences / DataStore',
    refresh: 'রিফ্রেশ',
    noPreferencesTitle: 'কোনো প্রেফারেন্স পাওয়া যায়নি',
    noPreferencesSubtitle:
        'এখনো কোনো পঠনযোগ্য SharedPreferences, DataStore বা সিকিউর প্রেফারেন্স এন্ট্রি পাওয়া যায়নি।',
    noLocalTablesTitle: 'এখনো কোনো লোকাল DB টেবিল নিবন্ধিত হয়নি।',
    noLocalTablesSubtitle:
        'এখনো কোনো পঠনযোগ্য SQLite বা Room টেবিল পাওয়া যায়নি। রিফ্রেশ-এ ট্যাপ করুন বা AppTrace.registerDbTable(…) কল করুন।',
    searchKeysHint: 'কী বা মান খুঁজুন...',
    filterRowsHint: 'সারি ফিল্টার করুন...',
    tapKeyHint: 'মান দেখতে বা কপি করতে যেকোনো কী-তে ট্যাপ করুন',
    tapRowHint: 'বিস্তারিত দেখতে বা কপি করতে যেকোনো সারিতে ট্যাপ করুন',
    hideValues: 'মান লুকান',
    revealValues: 'মান দেখান',
    copyJson: 'JSON কপি',
    noKeysStored: 'কোনো কী সংরক্ষিত নেই',
    noRowsInTable: 'টেবিলে কোনো সারি নেই',
    emptyTableSubtitle: 'এই টেবিলটি এখন খালি।',
    noMatchingKeys: 'কোনো মিলে যাওয়া কী নেই',
    noMatchingRows: 'কোনো মিলে যাওয়া সারি নেই',
    clearFilterSubtitle: 'সার্চ ফিল্টার মুছে আবার চেষ্টা করুন।',
  );

  bool get _isBangla => language == AppTraceLanguage.bangla;

  String tablesAndRows(int tables, int rows) => _isBangla
      ? '$tables টেবিল • $rows সারি'
      : '$tables tables • $rows rows';

  String rowsCount(int rows) => _isBangla ? '$rows সারি' : '$rows rows';

  String copied(String label) =>
      _isBangla ? '$label কপি হয়েছে' : '$label copied';

  /// Returns localized database strings for [language].
  static DbStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }
}
