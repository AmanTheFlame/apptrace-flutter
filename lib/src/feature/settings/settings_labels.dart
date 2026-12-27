/// English labels copied word-for-word from `apptrace-android` `SettingsContent.kt`
/// and `core/ui` strings.xml.
abstract final class SettingsLabels {
  static const themeSection = 'Theme & Appearance';
  static const themeSubtitle = 'Switch light or dark inspector UI';
  static const languageSection = 'Language';
  static const languageSubtitle = 'Display language for AppTrace UI';
  static const compactDensityTitle = 'Compact Feed Density';
  static const compactDensitySubtitle = 'Condense rows to 1-line path + metrics';

  static const permissionsSection = 'Permissions';
  static const notificationsTitle = 'Notifications';
  static const notificationsSubtitle = 'POST_NOTIFICATIONS • Live shade summary';
  static const permissionAllowed = 'ALLOWED';
  static const permissionOff = 'OFF';
  static const bubbleTitle = 'Floating Bubble';
  static const bubbleSubtitle = 'Display over other apps (SYSTEM_ALERT_WINDOW)';
  static const bubbleNeedsPermissions = 'NEEDS PERMISSIONS';
  static const bubbleNeedsNotification = 'NEEDS NOTIFICATION';
  static const bubbleNeedsOverlay = 'NEEDS OVERLAY';
  static const bubbleHeight = 'Bubble Height';
  static const bubbleNote =
      'Uses Android 11+ Bubbles (enable Bubbles under Notifications → Manage). '
      'Falls back to full screen if disabled.';
  static const autoCloseBubble = 'Auto-close bubble on app close';
  static const persistentNotificationTitle = 'Persistent Notification';
  static const persistentNotificationSubtitle = 'Live HTTP & crash count in shade';
  static const vibrationTitle = 'Vibrate on Crash / ANR';
  static const vibrationSubtitle = 'Haptic alert on crash or ANR capture';

  static const securitySection = 'Security & Biometrics';
  static const biometricTitle = 'Biometric Lock';
  static const biometricSubtitle = 'Require BiometricPrompt to open AppTrace';
  static const unlockGracePeriod = 'Unlock Grace Period';
  static const unlockGraceSubtitle = 'Grace period after leaving AppTrace';

  static const captureSection = 'Capture & Privacy';
  static const anrThresholdTitle = 'ANR Watchdog Threshold';
  static const anrThresholdSubtitle = 'Capture main thread stalls longer than';
  static const logRetentionTitle = 'Log Retention';
  static const logRetentionSubtitle =
      'Keep cached logs & crashes across restarts, auto-clear after';
  static const redactHeadersTitle = 'Redact Sensitive Headers';
  static const redactMaskingPrefix = 'Masking ';
  static const redactRawPrefix = 'Showing raw values (';
  static const confirmClearTitle = 'Skip clear feed confirmation';
  static const confirmClearSubtitle = 'Clear feed immediately without confirmation';

  static const groupingSection = 'Grouping';
  static const groupingSubtitle =
      'Choose which logs and screens collapse into expandable cards';
  static const groupingCountSuffix = ' on';

  static const networkSection = 'Network Simulation';
  static const networkSubtitle =
      'Throttle latency or simulate offline / 500 errors on every OkHttp call';

  static const deviceStudioSection = 'AppTrace Device Studio';
  static const deviceStudioTitle = 'Open Device Studio';
  static const deviceStudioSubtitle = 'Logcat, Memory Leaks & Live Profiler';
  static const deviceStudioAction = 'Open';
}
