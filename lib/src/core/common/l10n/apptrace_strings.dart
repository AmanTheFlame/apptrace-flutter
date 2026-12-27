import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Type-safe, zero-dependency localization table for **English (`en`)** and
/// **Bangla (`bn`)**.
///
/// Additional languages can be added simply by extending [AppTraceLanguage]
/// and providing a corresponding [AppTraceStrings] instance.
class AppTraceStrings {
  final AppTraceLanguage language;

  // Header & navigation
  final String live;
  final String paused;
  final String exportSession;
  final String pauseCapture;
  final String resumeCapture;
  final String clearFeed;
  final String tabFeed;
  final String tabActivity;
  final String badgeMocked;
  final String badgeCached;
  final String actionSearch;
  final String feedEmptySearchHint;
  final String feedEmptyDefaultHint;
  final String tabMocks;
  final String tabDb;
  final String tabSettings;

  // Feed tab
  final String bubbleAndNotifActive;
  final String bubbleActive;
  final String notifActive;
  final String overlayDisabled;
  final String customize;
  final String summaryApi;
  final String summaryCrash;
  final String summaryAnr;
  final String summaryEvents;
  final String searchFeedHint;
  final String filterAll;
  final String filterHttp;
  final String filterCrashes;
  final String filterAnr;
  final String filterEvents;
  final String noMatchingActions;

  // Mocks tab
  final String mockEngineTitle;
  final String mockEngineSubtitle;
  final String newRule;
  final String activeSuffix;
  final String noMockRules;
  final String noMockRulesHint;
  final String simulatedDelay;
  final String intercepting;
  final String bypassed;

  // Settings tab
  final String languageTitle;
  final String themeTitle;
  final String themeLight;
  final String themeDark;
  final String themeSystem;
  final String compactDensityTitle;
  final String compactDensitySubtitle;
  final String launcherTitle;
  final String floatingBubbleTitle;
  final String floatingBubbleSubtitle;
  final String persistentNotifTitle;
  final String persistentNotifSubtitle;
  final String vibrateOnAlertTitle;
  final String vibrateOnAlertSubtitle;
  final String bubbleDockPosition;
  final String capturePrivacyTitle;
  final String retentionPeriod;
  final String maxBodyLength;
  final String anrWatchdog;
  final String redactedHeaders;
  final String deviceStudio;
  final String biometricLockTitle;
  final String biometricLockSubtitle;
  final String gracePeriod;
  final String pruneExpired;
  final String mockBadge;

  // Shared UI components (core/ui)
  final String actionOk;
  final String actionDone;
  final String actionRetry;
  final String actionContinue;
  final String actionCancel;
  final String actionClose;
  final String actionDelete;
  final String actionClear;
  final String actionAll;
  final String actionBack;
  final String actionClearSearch;
  final String expandGroup;
  final String collapseGroup;
  final String logcatJumpTop;
  final String logcatJumpBottom;
  final String clearFeedTitle;
  final String clearFeedMessage;
  final String dontAskAgain;
  final String shareTitle;
  final String shareTextTitle;
  final String shareTextSubtitle;
  final String shareCurlTitle;
  final String shareCurlSubtitle;
  final String shareFileTitle;
  final String shareFileSubtitle;
  final String shareHarTitle;
  final String shareHarSubtitle;
  final String shareExportTitle;
  final String copyCurlTitle;
  final String copyCurlSubtitle;
  final String shareCurlOptionTitle;
  final String shareCurlOptionSubtitle;
  final String copyTextTitle;
  final String copyTextSubtitle;
  final String shareTextOptionTitle;
  final String shareTextOptionSubtitle;
  final String shareJsonFileTitle;
  final String shareTextFileTitle;
  final String curlCommandLabel;
  final String curlCommandHeading;
  final String actionShare;
  final String reportLabel;
  final String jsonTreeLabel;
  final String jsonRawLabel;
  final String jsonExpandAll;
  final String jsonCollapseAll;

  const AppTraceStrings._({
    required this.language,
    required this.live,
    required this.paused,
    required this.exportSession,
    required this.pauseCapture,
    required this.resumeCapture,
    required this.clearFeed,
    required this.tabFeed,
    required this.tabActivity,
    required this.badgeMocked,
    required this.badgeCached,
    required this.actionSearch,
    required this.feedEmptySearchHint,
    required this.feedEmptyDefaultHint,
    required this.tabMocks,
    required this.tabDb,
    required this.tabSettings,
    required this.bubbleAndNotifActive,
    required this.bubbleActive,
    required this.notifActive,
    required this.overlayDisabled,
    required this.customize,
    required this.summaryApi,
    required this.summaryCrash,
    required this.summaryAnr,
    required this.summaryEvents,
    required this.searchFeedHint,
    required this.filterAll,
    required this.filterHttp,
    required this.filterCrashes,
    required this.filterAnr,
    required this.filterEvents,
    required this.noMatchingActions,
    required this.mockEngineTitle,
    required this.mockEngineSubtitle,
    required this.newRule,
    required this.activeSuffix,
    required this.noMockRules,
    required this.noMockRulesHint,
    required this.simulatedDelay,
    required this.intercepting,
    required this.bypassed,
    required this.languageTitle,
    required this.themeTitle,
    required this.themeLight,
    required this.themeDark,
    required this.themeSystem,
    required this.compactDensityTitle,
    required this.compactDensitySubtitle,
    required this.launcherTitle,
    required this.floatingBubbleTitle,
    required this.floatingBubbleSubtitle,
    required this.persistentNotifTitle,
    required this.persistentNotifSubtitle,
    required this.vibrateOnAlertTitle,
    required this.vibrateOnAlertSubtitle,
    required this.bubbleDockPosition,
    required this.capturePrivacyTitle,
    required this.retentionPeriod,
    required this.maxBodyLength,
    required this.anrWatchdog,
    required this.redactedHeaders,
    required this.deviceStudio,
    required this.biometricLockTitle,
    required this.biometricLockSubtitle,
    required this.gracePeriod,
    required this.pruneExpired,
    required this.mockBadge,
    required this.actionOk,
    required this.actionDone,
    required this.actionRetry,
    required this.actionContinue,
    required this.actionCancel,
    required this.actionClose,
    required this.actionDelete,
    required this.actionClear,
    required this.actionAll,
    required this.actionBack,
    required this.actionClearSearch,
    required this.expandGroup,
    required this.collapseGroup,
    required this.logcatJumpTop,
    required this.logcatJumpBottom,
    required this.clearFeedTitle,
    required this.clearFeedMessage,
    required this.dontAskAgain,
    required this.shareTitle,
    required this.shareTextTitle,
    required this.shareTextSubtitle,
    required this.shareCurlTitle,
    required this.shareCurlSubtitle,
    required this.shareFileTitle,
    required this.shareFileSubtitle,
    required this.shareHarTitle,
    required this.shareHarSubtitle,
    required this.shareExportTitle,
    required this.copyCurlTitle,
    required this.copyCurlSubtitle,
    required this.shareCurlOptionTitle,
    required this.shareCurlOptionSubtitle,
    required this.copyTextTitle,
    required this.copyTextSubtitle,
    required this.shareTextOptionTitle,
    required this.shareTextOptionSubtitle,
    required this.shareJsonFileTitle,
    required this.shareTextFileTitle,
    required this.curlCommandLabel,
    required this.curlCommandHeading,
    required this.actionShare,
    required this.reportLabel,
    required this.jsonTreeLabel,
    required this.jsonRawLabel,
    required this.jsonExpandAll,
    required this.jsonCollapseAll,
  });

  static const AppTraceStrings english = AppTraceStrings._(
    language: AppTraceLanguage.english,
    live: 'Live',
    paused: 'Paused',
    exportSession: 'Export session (HAR / JSON / QA summary)',
    pauseCapture: 'Pause capture',
    resumeCapture: 'Resume capture',
    clearFeed: 'Clear feed',
    tabFeed: 'Feed',
    tabActivity: 'Activity',
    badgeMocked: 'MOCKED',
    badgeCached: 'CACHED',
    actionSearch: 'Search',
    feedEmptySearchHint: 'Try clearing your search or switching tabs.',
    feedEmptyDefaultHint:
        'Trigger an API call, event, crash, or ANR to see it here.',
    tabMocks: 'Mocks',
    tabDb: 'DB',
    tabSettings: 'Settings',
    bubbleAndNotifActive: 'Notification & floating bubble active',
    bubbleActive: 'Floating bubble active',
    notifActive: 'Persistent notification active',
    overlayDisabled: 'Overlay & notification disabled',
    customize: 'Customize',
    summaryApi: 'API',
    summaryCrash: 'CRASH',
    summaryAnr: 'ANR',
    summaryEvents: 'EVENTS',
    searchFeedHint: 'Search URL, status, crash, or event…',
    filterAll: 'All',
    filterHttp: 'HTTP',
    filterCrashes: 'Crashes',
    filterAnr: 'ANR',
    filterEvents: 'Events',
    noMatchingActions: 'No matching actions captured.',
    mockEngineTitle: 'API Mock Engine',
    mockEngineSubtitle:
        'Intercept matching requests and return custom JSON or errors.',
    newRule: 'New Rule',
    activeSuffix: 'active',
    noMockRules: 'No mock rules configured yet.',
    noMockRulesHint: 'Tap "New Rule" to intercept Dio or http requests.',
    simulatedDelay: 'Simulated delay',
    intercepting: 'Intercepting',
    bypassed: 'Bypassed',
    languageTitle: 'Language',
    themeTitle: 'Theme & Appearance',
    themeLight: 'Light',
    themeDark: 'Dark',
    themeSystem: 'System',
    compactDensityTitle: 'Compact Feed Density',
    compactDensitySubtitle: 'Show more transactions per screen',
    launcherTitle: 'Launcher & Notification',
    floatingBubbleTitle: 'Floating In-App Bubble',
    floatingBubbleSubtitle: 'Draggable overlay icon in host app',
    persistentNotifTitle: 'Persistent Notification',
    persistentNotifSubtitle: 'Live HTTP & crash count in shade',
    vibrateOnAlertTitle: 'Vibrate on Crash / ANR',
    vibrateOnAlertSubtitle: 'Trigger haptic feedback on fatal errors or stalls',
    bubbleDockPosition: 'Bubble Dock Position',
    capturePrivacyTitle: 'Capture & Privacy',
    retentionPeriod: 'Retention Period',
    maxBodyLength: 'Max Body Length',
    anrWatchdog: 'ANR Watchdog',
    redactedHeaders: 'Redacted Headers',
    deviceStudio: 'Device Studio',
    biometricLockTitle: 'Biometric Lock',
    biometricLockSubtitle:
        'Require authentication before opening Inspector Hub',
    gracePeriod: 'Grace Period',
    pruneExpired: 'Prune Expired',
    mockBadge: 'MOCK',
    actionOk: 'OK',
    actionDone: 'Done',
    actionRetry: 'Retry',
    actionContinue: 'Continue',
    actionCancel: 'Cancel',
    actionClose: 'Close',
    actionDelete: 'Delete',
    actionClear: 'Clear',
    actionAll: 'All',
    actionBack: 'Back',
    actionClearSearch: 'Clear search',
    expandGroup: 'Expand group',
    collapseGroup: 'Collapse group',
    logcatJumpTop: 'Jump to latest',
    logcatJumpBottom: 'Jump to bottom',
    clearFeedTitle: 'Clear Feed?',
    clearFeedMessage: 'This will remove all captured HTTP logs, crashes, ANRs, and events from the current session.',
    dontAskAgain: "Don't ask again (can be changed in Settings)",
    shareTitle: 'Share Transaction',
    shareTextTitle: 'Share as text',
    shareTextSubtitle: 'Full headers, body, status, and timing',
    shareCurlTitle: 'Share as curl command',
    shareCurlSubtitle: 'Replay request directly in terminal or Postman',
    shareFileTitle: 'Share as file',
    shareFileSubtitle: 'Export formatted transaction as .txt file',
    shareHarTitle: 'Share as .har file',
    shareHarSubtitle: 'HTTP Archive format for Chrome DevTools / Charles',
    shareExportTitle: 'Share & Export',
    copyCurlTitle: 'Copy cURL',
    copyCurlSubtitle: 'Paste directly into terminal or Postman',
    shareCurlOptionTitle: 'Share cURL',
    shareCurlOptionSubtitle: 'Send cURL to Slack, email, or another app',
    copyTextTitle: 'Copy as Text',
    copyTextSubtitle: 'Full formatted report to clipboard',
    shareTextOptionTitle: 'Share as Text',
    shareTextOptionSubtitle: 'Share readable summary with other apps',
    shareJsonFileTitle: 'Share as JSON File',
    shareTextFileTitle: 'Share as Text File',
    curlCommandLabel: 'cURL command',
    curlCommandHeading: 'cURL Command',
    actionShare: 'Share',
    reportLabel: 'Report',
    jsonTreeLabel: 'Tree',
    jsonRawLabel: 'Raw',
    jsonExpandAll: 'Expand all',
    jsonCollapseAll: 'Collapse all',
  );

  static const AppTraceStrings bangla = AppTraceStrings._(
    language: AppTraceLanguage.bangla,
    live: 'লাইভ',
    paused: 'বিরতি',
    exportSession: 'সেশন এক্সপোর্ট (HAR / JSON / QA রিপোর্ট)',
    pauseCapture: 'ক্যাপচার থামান',
    resumeCapture: 'ক্যাপচার চালু করুন',
    clearFeed: 'ফিড মুছুন',
    tabFeed: 'ফিড',
    tabActivity: 'অ্যাক্টিভিটি',
    badgeMocked: 'মক করা',
    badgeCached: 'ক্যাশ করা',
    actionSearch: 'খুঁজুন',
    feedEmptySearchHint: 'অনুসন্ধান মুছে ফেলুন বা ট্যাব পরিবর্তন করুন।',
    feedEmptyDefaultHint:
        'এখানে দেখতে একটি API কল, ইভেন্ট, ক্র্যাশ বা ANR ট্রিগার করুন।',
    tabMocks: 'মক',
    tabDb: 'ডিবি',
    tabSettings: 'সেটিংস',
    bubbleAndNotifActive: 'নোটিফিকেশন ও ফ্লোটিং বাবল চালু',
    bubbleActive: 'ফ্লোটিং বাবল চালু',
    notifActive: 'স্থায়ী নোটিফিকেশন চালু',
    overlayDisabled: 'ওভারলে ও নোটিফিকেশন বন্ধ',
    customize: 'কাস্টমাইজ',
    summaryApi: 'API',
    summaryCrash: 'ক্র্যাশ',
    summaryAnr: 'ANR',
    summaryEvents: 'ইভেন্ট',
    searchFeedHint: 'URL, স্ট্যাটাস, ক্র্যাশ বা ইভেন্ট খুঁজুন…',
    filterAll: 'সব',
    filterHttp: 'HTTP',
    filterCrashes: 'ক্র্যাশ',
    filterAnr: 'ANR',
    filterEvents: 'ইভেন্ট',
    noMatchingActions: 'কোনো মিল পাওয়া যায়নি।',
    mockEngineTitle: 'API মক ইঞ্জিন',
    mockEngineSubtitle:
        'মিল থাকা রিকোয়েস্ট ইন্টারসেপ্ট করে কাস্টম JSON বা এরর দিন।',
    newRule: 'নতুন রুল',
    activeSuffix: 'সক্রিয়',
    noMockRules: 'কোনো মক রুল নেই',
    noMockRulesHint:
        'Dio বা http রিকোয়েস্ট ইন্টারসেপ্ট করতে "নতুন রুল"-এ ট্যাপ করুন।',
    simulatedDelay: 'বিলম্ব সময়',
    intercepting: 'সক্রিয়',
    bypassed: 'বাইপাসড',
    languageTitle: 'ভাষা',
    themeTitle: 'থিম ও অ্যাপিয়ারেন্স',
    themeLight: 'লাইট',
    themeDark: 'ডার্ক',
    themeSystem: 'সিস্টেম',
    compactDensityTitle: 'কমপ্যাক্ট ফিড',
    compactDensitySubtitle: 'এক স্ক্রিনে বেশি ট্রানজ্যাকশন দেখান',
    launcherTitle: 'লঞ্চার ও নোটিফিকেশন',
    floatingBubbleTitle: 'ফ্লোটিং ইন-অ্যাপ বাবল',
    floatingBubbleSubtitle: 'অ্যাপের উপর ড্র্যাগযোগ্য আইকন',
    persistentNotifTitle: 'স্থায়ী নোটিফিকেশন',
    persistentNotifSubtitle: 'নোটিফিকেশন বারে লাইভ HTTP ও ক্র্যাশ সংখ্যা',
    vibrateOnAlertTitle: 'ক্র্যাশ / ANR-এ ভাইব্রেশন',
    vibrateOnAlertSubtitle: 'ক্র্যাশ বা ANR হলে ভাইব্রেট করবে',
    bubbleDockPosition: 'বাবলের অবস্থান',
    capturePrivacyTitle: 'ক্যাপচার ও প্রাইভেসি',
    retentionPeriod: 'সংরক্ষণ সময়কাল',
    maxBodyLength: 'সর্বোচ্চ বডি সাইজ',
    anrWatchdog: 'ANR থ্রেশহোল্ড',
    redactedHeaders: 'গোপনীয় হেডারসমূহ',
    deviceStudio: 'ডিভাইস স্টুডিও',
    biometricLockTitle: 'বায়োমেট্রিক লক',
    biometricLockSubtitle: 'ইনস্পেক্টর খোলার আগে অথেনটিকেশন প্রয়োজন',
    gracePeriod: 'গ্রেস পিরিয়ড',
    pruneExpired: 'পুরোনো লগ মুছুন',
    mockBadge: 'মক',
    actionOk: 'OK',
    actionDone: 'Done',
    actionRetry: 'Retry',
    actionContinue: 'Continue',
    actionCancel: 'বাতিল',
    actionClose: 'বন্ধ করুন',
    actionDelete: 'ডিলিট',
    actionClear: 'মুছুন',
    actionAll: 'সব',
    actionBack: 'ফিরুন',
    actionClearSearch: 'সার্চ মুছুন',
    expandGroup: 'Expand group',
    collapseGroup: 'Collapse group',
    logcatJumpTop: 'সর্বশেষ এন্ট্রিতে যান',
    logcatJumpBottom: 'নিচে যান',
    clearFeedTitle: 'ফিড মুছবেন?',
    clearFeedMessage:
        'বর্তমান সেশনের সব HTTP লগ, ক্র্যাশ, ANR এবং ইভেন্ট মুছে যাবে।',
    dontAskAgain: 'আর জিজ্ঞাসা করবেন না (সেটিংস থেকে পরিবর্তনযোগ্য)',
    shareTitle: 'ট্রানজেকশন শেয়ার করুন',
    shareTextTitle: 'টেক্সট হিসেবে শেয়ার',
    shareTextSubtitle: 'সম্পূর্ণ হেডার, বডি, স্ট্যাটাস ও সময়',
    shareCurlTitle: 'cURL কমান্ড হিসেবে শেয়ার',
    shareCurlSubtitle: 'টার্মিনাল বা Postman-এ সরাসরি রিপ্লে করুন',
    shareFileTitle: 'ফাইল হিসেবে শেয়ার',
    shareFileSubtitle: '.txt ফাইল হিসেবে এক্সপোর্ট করুন',
    shareHarTitle: '.har ফাইল হিসেবে শেয়ার',
    shareHarSubtitle: 'Chrome DevTools / Charles-এর জন্য HAR ফরম্যাট',
    shareExportTitle: 'শেয়ার ও এক্সপোর্ট',
    copyCurlTitle: 'cURL কপি',
    copyCurlSubtitle: 'সরাসরি টার্মিনাল বা Postman-এ পেস্ট করুন',
    shareCurlOptionTitle: 'cURL শেয়ার',
    shareCurlOptionSubtitle: 'Slack, ইমেইল বা অন্য অ্যাপে cURL পাঠান',
    copyTextTitle: 'টেক্সট হিসেবে কপি',
    copyTextSubtitle: 'সম্পূর্ণ রিপোর্ট ক্লিপবোর্ডে',
    shareTextOptionTitle: 'টেক্সট হিসেবে শেয়ার',
    shareTextOptionSubtitle: 'পঠনযোগ্য সারাংশ অন্য অ্যাপে শেয়ার করুন',
    shareJsonFileTitle: 'JSON ফাইল হিসেবে শেয়ার',
    shareTextFileTitle: 'টেক্সট ফাইল হিসেবে শেয়ার',
    curlCommandLabel: 'cURL কমান্ড',
    curlCommandHeading: 'cURL কমান্ড',
    actionShare: 'শেয়ার',
    reportLabel: 'রিপোর্ট',
    jsonTreeLabel: 'ট্রি',
    jsonRawLabel: 'Raw',
    jsonExpandAll: 'সব খুলুন',
    jsonCollapseAll: 'সব বন্ধ করুন',
  );

  /// Android `apptrace_counts_pair`: "%1$s · %2$s".
  String countsPair(String first, String second) => '$first · $second';

  /// Android `apptrace_api_call_count` plural.
  String apiCallCount(int n) =>
      _isBangla ? '$n টি API কল' : (n == 1 ? '$n API call' : '$n API calls');

  /// Android `apptrace_event_count` plural.
  String eventCount(int n) =>
      _isBangla ? '$n টি ইভেন্ট' : (n == 1 ? '$n event' : '$n events');

  /// Android `apptrace_mock_selected_count`.
  String selectedCount(int n) => _isBangla ? '$nটি নির্বাচিত' : '$n selected';

  /// Android `apptrace_mock_active_count`.
  String mockActiveCount(int active, int total) =>
      _isBangla ? '$active/$total সক্রিয়' : '$active/$total active';

  /// Android `apptrace_message_copied_format`, used for clipboard confirmations.
  String copiedToClipboard(String label) => _isBangla
      ? '$label ক্লিপবোর্ডে কপি হয়েছে'
      : '$label copied to clipboard';

  /// Progress text for large payloads still being revealed in chunks.
  String fetchingProgress(String shown, String total) => _isBangla
      ? 'আনা হচ্ছে… ($shown / $total)'
      : 'Fetching… ($shown / $total)';

  bool get _isBangla => language == AppTraceLanguage.bangla;

  /// Returns localized strings for [language].
  static AppTraceStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }
}
