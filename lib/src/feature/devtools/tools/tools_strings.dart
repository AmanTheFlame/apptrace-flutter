/// English copy for the Device Studio Tools tab, ported word-for-word from
/// the Android `feature/tools` module.
class ToolsStrings {
  ToolsStrings._();

  static const String deviceInfoTitle = 'DEVICE & BUILD INFO';
  static const String copyReport = 'Copy Report';
  static const String deviceReportLabel = 'Device Report';
  static const String copied = 'Copied';
  static const String deeplinkTitle = 'DEEPLINK LAUNCHER';
  static const String deeplinkPlaceholder = 'myapp://product/42 or https://...';
  static const String launchDeeplink = 'Launch Deeplink';
  static String deeplinkNoActivity(String message) =>
      'No activity found for URI: $message';
  static const String quickActionsTitle = 'QUICK APP ACTIONS';
  static const String appInfo = 'App Info';
  static const String clearCache = 'Clear Cache';
  static const String bugSnapshot = 'Bug Snapshot';
  static const String bugSnapshotSubject = 'AppTrace Bug Snapshot';
  static const String bugSnapshotFileName = 'apptrace-bug-snapshot.md';
  static const String restartApp = 'Restart App';
  static const String clearCacheTitle = 'Clear app cache?';
  static const String clearCacheMessage =
      "This will delete all temporary files inside this app's internal cache directory.";
  static String clearCacheResult(int deleted) =>
      'Cleared $deleted cache item(s)';
  static const String restartTitle = 'Restart app?';
  static const String restartMessage =
      'The app process will close and relaunch from the start screen.';
  static const String restart = 'Restart';
  static const String cancel = 'Cancel';

  static const String fileBrowserTitle = 'FILE & CACHE BROWSER';
  static const String cacheDirLabel = 'cacheDir';
  static const String filesDirLabel = 'filesDir';
  static const String up = '↑ Up';
  static const String emptyDirectory = 'Empty directory';
  static const String delete = 'Delete';
  static String deleteEntryTitle(String name) => 'Delete "$name"?';
  static String deleteEntryMessage({required bool isDirectory}) =>
      'This will permanently remove this ${isDirectory ? 'directory' : 'file'} from internal storage.';
  static String previewTitle(String name) => 'Preview: $name';
  static String deletedEntry(String name) => 'Deleted $name';

  static const String featureFlagsTitle = 'FEATURE FLAGS / CONFIG OVERRIDES';
  static const String featureFlagsEmpty =
      'Register flags via FeatureFlagRegistry or add an override below.';
  static const String flagKeyPlaceholder = 'flag_key';
  static const String flagValuePlaceholder = 'true / value';
  static const String applyOverride = 'Apply Override';
  static const String reset = 'Reset';
  static String overrideValue(String value) => 'Override: $value';
  static String defaultValue(String value) => 'Default: $value';

  static const String layoutTitle = 'LAYOUT HIERARCHY SNAPSHOT';
  static const String captureTree = 'Capture Tree';
  static const String copy = 'Copy';
  static const String layoutTreeLabel = 'Layout Tree';
  static const String noActiveWindow = 'No active window';

  static const String backgroundJobsTitle = 'BACKGROUND JOBS';
  static const String refresh = 'Refresh';
  static const String clear = 'Clear';
  static const String backgroundJobsEmpty =
      'No active WorkManager or JobScheduler jobs detected.';
  static const String clearBackgroundJobsTitle = 'Clear background jobs?';
  static const String clearBackgroundJobsMessage =
      'This will remove all recorded background job entries from this session.';
  static const String openWorkerDetails = 'Open worker details';
  static const String copiedWorkerReport = 'Copied worker report';
  static const String workerInfo = 'WORKER INFO';
  static String workerLogs(int count) => 'WORKER LOGS ($count)';
  static const String noExecutionLogs =
      'No execution log entries recorded yet.';
  static const String jobId = 'ID';
  static const String jobRetries = 'Retries';
  static const String jobUpdated = 'Updated';
  static const String jobLastError = 'Last Error';
}
