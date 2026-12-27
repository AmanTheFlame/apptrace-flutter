import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Typed English + Bangla copy for the Device Studio tools and studio chrome.
class DevtoolsStrings {
  final AppTraceLanguage language;

  final String deviceInfoTitle;
  final String copyReport;
  final String deviceReportLabel;
  final String copied;
  final String copy;
  final String refresh;
  final String deeplinkTitle;
  final String deeplinkPlaceholder;
  final String launchDeeplink;
  final String quickActionsTitle;
  final String appInfo;
  final String clearCache;
  final String bugSnapshot;
  final String bugSnapshotSubject;
  final String restartApp;
  final String clearCacheTitle;
  final String clearCacheMessage;
  final String restartTitle;
  final String restartMessage;
  final String restart;
  final String fileBrowserTitle;
  final String cacheDirLabel;
  final String filesDirLabel;
  final String up;
  final String emptyDirectory;
  final String directory;
  final String featureFlagsTitle;
  final String featureFlagsEmpty;
  final String flagKeyPlaceholder;
  final String flagValuePlaceholder;
  final String applyOverride;
  final String reset;
  final String layoutTitle;
  final String captureTree;
  final String layoutTreeLabel;
  final String noActiveWindow;
  final String backgroundJobsTitle;
  final String backgroundJobsEmpty;
  final String clearBackgroundJobsTitle;
  final String clearBackgroundJobsMessage;
  final String openWorkerDetails;
  final String copiedWorkerReport;
  final String workerInfo;
  final String noExecutionLogs;
  final String jobId;
  final String jobRetries;
  final String jobUpdated;
  final String jobLastError;
  final String descLogcat;
  final String descLeaks;
  final String descProfiler;
  final String descCompose;
  final String descLifecycle;
  final String descTools;
  final String descScreens;

  const DevtoolsStrings._({
    required this.language,
    required this.deviceInfoTitle,
    required this.copyReport,
    required this.deviceReportLabel,
    required this.copied,
    required this.copy,
    required this.refresh,
    required this.deeplinkTitle,
    required this.deeplinkPlaceholder,
    required this.launchDeeplink,
    required this.quickActionsTitle,
    required this.appInfo,
    required this.clearCache,
    required this.bugSnapshot,
    required this.bugSnapshotSubject,
    required this.restartApp,
    required this.clearCacheTitle,
    required this.clearCacheMessage,
    required this.restartTitle,
    required this.restartMessage,
    required this.restart,
    required this.fileBrowserTitle,
    required this.cacheDirLabel,
    required this.filesDirLabel,
    required this.up,
    required this.emptyDirectory,
    required this.directory,
    required this.featureFlagsTitle,
    required this.featureFlagsEmpty,
    required this.flagKeyPlaceholder,
    required this.flagValuePlaceholder,
    required this.applyOverride,
    required this.reset,
    required this.layoutTitle,
    required this.captureTree,
    required this.layoutTreeLabel,
    required this.noActiveWindow,
    required this.backgroundJobsTitle,
    required this.backgroundJobsEmpty,
    required this.clearBackgroundJobsTitle,
    required this.clearBackgroundJobsMessage,
    required this.openWorkerDetails,
    required this.copiedWorkerReport,
    required this.workerInfo,
    required this.noExecutionLogs,
    required this.jobId,
    required this.jobRetries,
    required this.jobUpdated,
    required this.jobLastError,
    required this.descLogcat,
    required this.descLeaks,
    required this.descProfiler,
    required this.descCompose,
    required this.descLifecycle,
    required this.descTools,
    required this.descScreens,
  });

  static const english = DevtoolsStrings._(
    language: AppTraceLanguage.english,
    deviceInfoTitle: 'DEVICE & BUILD INFO',
    copyReport: 'Copy Report',
    deviceReportLabel: 'Device Report',
    copied: 'Copied',
    copy: 'Copy',
    refresh: 'Refresh',
    deeplinkTitle: 'DEEPLINK LAUNCHER',
    deeplinkPlaceholder: 'myapp://product/42 or https://...',
    launchDeeplink: 'Launch Deeplink',
    quickActionsTitle: 'QUICK APP ACTIONS',
    appInfo: 'App Info',
    clearCache: 'Clear Cache',
    bugSnapshot: 'Bug Snapshot',
    bugSnapshotSubject: 'AppTrace Bug Snapshot',
    restartApp: 'Restart App',
    clearCacheTitle: 'Clear app cache?',
    clearCacheMessage:
        "This will delete all temporary files inside this app's internal cache directory.",
    restartTitle: 'Restart app?',
    restartMessage:
        'The app process will close and relaunch from the start screen.',
    restart: 'Restart',
    fileBrowserTitle: 'FILE & CACHE BROWSER',
    cacheDirLabel: 'cacheDir',
    filesDirLabel: 'filesDir',
    up: '↑ Up',
    emptyDirectory: 'Empty directory',
    directory: 'Directory',
    featureFlagsTitle: 'FEATURE FLAGS / CONFIG OVERRIDES',
    featureFlagsEmpty:
        'Register flags via FeatureFlagRegistry or add an override below.',
    flagKeyPlaceholder: 'flag_key',
    flagValuePlaceholder: 'true / value',
    applyOverride: 'Apply Override',
    reset: 'Reset',
    layoutTitle: 'LAYOUT HIERARCHY SNAPSHOT',
    captureTree: 'Capture Tree',
    layoutTreeLabel: 'Layout Tree',
    noActiveWindow: 'No active window',
    backgroundJobsTitle: 'BACKGROUND JOBS',
    backgroundJobsEmpty:
        'No active WorkManager or JobScheduler jobs detected.',
    clearBackgroundJobsTitle: 'Clear background jobs?',
    clearBackgroundJobsMessage:
        'This will remove all recorded background job entries from this session.',
    openWorkerDetails: 'Open worker details',
    copiedWorkerReport: 'Copied worker report',
    workerInfo: 'WORKER INFO',
    noExecutionLogs: 'No execution log entries recorded yet.',
    jobId: 'ID',
    jobRetries: 'Retries',
    jobUpdated: 'Updated',
    jobLastError: 'Last Error',
    descLogcat: 'Live host-app logs filtered by level, tag, and message.',
    descLeaks: 'Detects destroyed Activities retained in memory after GC.',
    descProfiler: 'Live FPS, dropped frames, JVM/native heap, and thread count.',
    descCompose:
        'Tracks recomposition count, rate, and stability by composable name.',
    descLifecycle: 'Records Activity lifecycle transitions and foreground durations.',
    descTools:
        'Device/build info, deeplink launcher, file browser, flags, and layout snapshot.',
    descScreens:
        'Lifecycle timeline (Activity, Fragment, Screen) and Compose recompositions.',
  );

  static const bangla = DevtoolsStrings._(
    language: AppTraceLanguage.bangla,
    deviceInfoTitle: 'ডিভাইস ও বিল্ড তথ্য',
    copyReport: 'রিপোর্ট কপি',
    deviceReportLabel: 'ডিভাইস রিপোর্ট',
    copied: 'কপি হয়েছে',
    copy: 'কপি',
    refresh: 'রিফ্রেশ',
    deeplinkTitle: 'ডিপলিংক লঞ্চার',
    deeplinkPlaceholder: 'myapp://product/42 বা https://...',
    launchDeeplink: 'ডিপলিংক চালু করুন',
    quickActionsTitle: 'দ্রুত অ্যাপ অ্যাকশন',
    appInfo: 'অ্যাপের তথ্য',
    clearCache: 'ক্যাশ মুছুন',
    bugSnapshot: 'বাগ স্ন্যাপশট',
    bugSnapshotSubject: 'AppTrace বাগ স্ন্যাপশট',
    restartApp: 'অ্যাপ রিস্টার্ট করুন',
    clearCacheTitle: 'অ্যাপের ক্যাশ মুছবেন?',
    clearCacheMessage:
        'এটি এই অ্যাপের অভ্যন্তরীণ ক্যাশ ডিরেক্টরির সব অস্থায়ী ফাইল মুছে ফেলবে।',
    restartTitle: 'অ্যাপ রিস্টার্ট করবেন?',
    restartMessage:
        'অ্যাপ প্রক্রিয়াটি বন্ধ হয়ে শুরুর স্ক্রিন থেকে আবার চালু হবে।',
    restart: 'রিস্টার্ট',
    fileBrowserTitle: 'ফাইল ও ক্যাশ ব্রাউজার',
    cacheDirLabel: 'cacheDir',
    filesDirLabel: 'filesDir',
    up: '↑ উপরে',
    emptyDirectory: 'ডিরেক্টরি খালি',
    directory: 'ডিরেক্টরি',
    featureFlagsTitle: 'ফিচার ফ্ল্যাগ / কনফিগ ওভাররাইড',
    featureFlagsEmpty:
        'FeatureFlagRegistry দিয়ে ফ্ল্যাগ নিবন্ধন করুন অথবা নিচে একটি ওভাররাইড যোগ করুন।',
    flagKeyPlaceholder: 'ফ্ল্যাগের কী',
    flagValuePlaceholder: 'true / মান',
    applyOverride: 'ওভাররাইড প্রয়োগ করুন',
    reset: 'রিসেট',
    layoutTitle: 'লেআউট হায়ারার্কি স্ন্যাপশট',
    captureTree: 'ট্রি ক্যাপচার করুন',
    layoutTreeLabel: 'লেআউট ট্রি',
    noActiveWindow: 'কোনো সক্রিয় উইন্ডো নেই',
    backgroundJobsTitle: 'ব্যাকগ্রাউন্ড জব',
    backgroundJobsEmpty:
        'কোনো সক্রিয় WorkManager বা JobScheduler জব পাওয়া যায়নি।',
    clearBackgroundJobsTitle: 'ব্যাকগ্রাউন্ড জব মুছবেন?',
    clearBackgroundJobsMessage:
        'এটি এই সেশনের সব রেকর্ড করা ব্যাকগ্রাউন্ড জব এন্ট্রি মুছে ফেলবে।',
    openWorkerDetails: 'ওয়ার্কারের বিস্তারিত খুলুন',
    copiedWorkerReport: 'ওয়ার্কার রিপোর্ট কপি হয়েছে',
    workerInfo: 'ওয়ার্কার তথ্য',
    noExecutionLogs: 'এখনো কোনো এক্সিকিউশন লগ এন্ট্রি রেকর্ড হয়নি।',
    jobId: 'আইডি',
    jobRetries: 'পুনরায় চেষ্টা',
    jobUpdated: 'আপডেট হয়েছে',
    jobLastError: 'শেষ ত্রুটি',
    descLogcat: 'লেভেল, ট্যাগ ও মেসেজ দিয়ে ফিল্টার করা লাইভ হোস্ট-অ্যাপ লগ।',
    descLeaks: 'GC-এর পরেও মেমরিতে থেকে যাওয়া ধ্বংস হওয়া Activity শনাক্ত করে।',
    descProfiler: 'লাইভ FPS, ড্রপড ফ্রেম, JVM/নেটিভ হিপ ও থ্রেড সংখ্যা।',
    descCompose: 'কম্পোজেবলের নাম অনুযায়ী রিকম্পোজিশন সংখ্যা, হার ও স্থিতিশীলতা ট্র্যাক করে।',
    descLifecycle: 'Activity লাইফসাইকেল পরিবর্তন ও ফোরগ্রাউন্ড সময়কাল রেকর্ড করে।',
    descTools: 'ডিভাইস/বিল্ড তথ্য, ডিপলিংক লঞ্চার, ফাইল ব্রাউজার, ফ্ল্যাগ ও লেআউট স্ন্যাপশট।',
    descScreens: 'লাইফসাইকেল টাইমলাইন (Activity, Fragment, Screen) ও Compose রিকম্পোজিশন।',
  );

  static DevtoolsStrings of(AppTraceLanguage language) => switch (language) {
    AppTraceLanguage.bangla => bangla,
    AppTraceLanguage.english => english,
  };

  bool get _isBangla => language == AppTraceLanguage.bangla;

  AppTraceStrings get core => AppTraceStrings.of(language);

  String deeplinkNoActivity(String message) => _isBangla
      ? 'URI-এর জন্য কোনো অ্যাক্টিভিটি পাওয়া যায়নি: $message'
      : 'No activity found for URI: $message';

  String clearCacheResult(int deleted) => _isBangla
      ? '$deleted টি ক্যাশ আইটেম মুছে ফেলা হয়েছে'
      : 'Cleared $deleted cache item(s)';

  String deleteEntryTitle(String name) =>
      _isBangla ? '"$name" ডিলিট করবেন?' : 'Delete "$name"?';

  String deleteEntryMessage({required bool isDirectory}) => _isBangla
      ? 'এটি অভ্যন্তরীণ স্টোরেজ থেকে এই ${isDirectory ? 'ডিরেক্টরিটি' : 'ফাইলটি'} স্থায়ীভাবে মুছে ফেলবে।'
      : 'This will permanently remove this ${isDirectory ? 'directory' : 'file'} from internal storage.';

  String previewTitle(String name) =>
      _isBangla ? 'প্রিভিউ: $name' : 'Preview: $name';

  String deletedEntry(String name) =>
      _isBangla ? '$name ডিলিট হয়েছে' : 'Deleted $name';

  String overrideValue(String value) =>
      _isBangla ? 'ওভাররাইড: $value' : 'Override: $value';

  String defaultValue(String value) =>
      _isBangla ? 'ডিফল্ট: $value' : 'Default: $value';

  String workerLogs(int count) =>
      _isBangla ? 'ওয়ার্কার লগ ($count)' : 'WORKER LOGS ($count)';

  String retryCountDetail(int count) =>
      _isBangla ? 'পুনরায় চেষ্টা: $count' : 'retries: $count';

  String logCountDetail(int count) =>
      _isBangla ? '$count টি লগ' : '$count logs';

  String unableToPreview(Object error) => _isBangla
      ? 'প্রিভিউ দেখানো যাচ্ছে না: $error'
      : 'Unable to preview: $error';

  String truncatedPreview(int totalBytes) => _isBangla
      ? '… (ছোট করা হয়েছে, মোট $totalBytes বাইট)'
      : '… (truncated, $totalBytes bytes total)';
}
