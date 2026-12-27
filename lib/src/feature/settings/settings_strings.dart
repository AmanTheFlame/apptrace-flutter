import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Settings-tab UI text in English and Bangla. Shared labels (theme, language,
/// biometric lock, etc.) live in `AppTraceStrings` and are not repeated here.
class SettingsStrings {
  final AppTraceLanguage language;

  final String appearanceSection;
  final String themeTitle;
  final String languageTitle;
  final String compactDensityTitle;
  final String themeSubtitle;
  final String languageSubtitle;
  final String compactDensitySubtitle;

  final String permissionsSection;
  final String notificationsTitle;
  final String notificationsSubtitle;
  final String permissionAllowed;
  final String permissionOff;
  final String persistentNotificationTitle;
  final String vibrationTitle;
  final String bubbleTitle;
  final String bubbleSubtitle;
  final String bubbleNeedsPermissions;
  final String bubbleNeedsNotification;
  final String bubbleNeedsOverlay;
  final String grantOverlayPermission;
  final String bubbleHeight;
  final String bubbleNote;
  final String autoCloseBubble;
  final String persistentNotificationSubtitle;
  final String vibrationSubtitle;
  final String dismiss;

  final String bubbleSmall;
  final String bubbleMedium;
  final String bubbleLarge;

  final String securitySection;
  final String biometricTitle;
  final String biometricSubtitle;
  final String unlockGracePeriod;
  final String unlockGraceSubtitle;
  final String viewLockScreen;
  final String blockScreenshotsTitle;
  final String blockScreenshotsSubtitle;

  final String capturePrivacySection;
  final String anrThresholdTitle;
  final String anrThresholdSubtitle;
  final String logRetentionTitle;
  final String logRetentionSubtitle;
  final String redactHeadersTitle;
  final String confirmClearTitle;
  final String confirmClearSubtitle;

  final String groupingSection;
  final String groupingSubtitle;
  final String groupHttpTitle;
  final String groupHttpSubtitle;
  final String groupEventsTitle;
  final String groupEventsSubtitle;
  final String groupCrashesTitle;
  final String groupCrashesSubtitle;
  final String groupAnrTitle;
  final String groupAnrSubtitle;
  final String groupMockTitle;
  final String groupMockSubtitle;
  final String groupLifecycleTitle;
  final String groupLifecycleSubtitle;
  final String groupRecompositionTitle;
  final String groupRecompositionSubtitle;
  final String groupLeaksTitle;
  final String groupLeaksSubtitle;
  final String groupLogcatTitle;
  final String groupLogcatSubtitle;

  final String networkSection;
  final String networkSubtitle;
  final String networkOff;
  final String networkFast4g;
  final String networkSlow3g;
  final String networkHighLatency;
  final String networkServer500;
  final String networkOffline;

  final String deviceStudioSection;
  final String deviceStudioTitle;
  final String deviceStudioSubtitle;
  final String deviceStudioAction;

  const SettingsStrings._({
    required this.language,
    required this.appearanceSection,
    required this.themeTitle,
    required this.languageTitle,
    required this.compactDensityTitle,
    required this.themeSubtitle,
    required this.languageSubtitle,
    required this.compactDensitySubtitle,
    required this.permissionsSection,
    required this.notificationsTitle,
    required this.notificationsSubtitle,
    required this.permissionAllowed,
    required this.permissionOff,
    required this.persistentNotificationTitle,
    required this.vibrationTitle,
    required this.bubbleTitle,
    required this.bubbleSubtitle,
    required this.bubbleNeedsPermissions,
    required this.bubbleNeedsNotification,
    required this.bubbleNeedsOverlay,
    required this.grantOverlayPermission,
    required this.bubbleHeight,
    required this.bubbleNote,
    required this.autoCloseBubble,
    required this.persistentNotificationSubtitle,
    required this.vibrationSubtitle,
    required this.dismiss,
    required this.bubbleSmall,
    required this.bubbleMedium,
    required this.bubbleLarge,
    required this.securitySection,
    required this.biometricTitle,
    required this.biometricSubtitle,
    required this.unlockGracePeriod,
    required this.unlockGraceSubtitle,
    required this.viewLockScreen,
    required this.blockScreenshotsTitle,
    required this.blockScreenshotsSubtitle,
    required this.capturePrivacySection,
    required this.anrThresholdTitle,
    required this.anrThresholdSubtitle,
    required this.logRetentionTitle,
    required this.logRetentionSubtitle,
    required this.redactHeadersTitle,
    required this.confirmClearTitle,
    required this.confirmClearSubtitle,
    required this.groupingSection,
    required this.groupingSubtitle,
    required this.groupHttpTitle,
    required this.groupHttpSubtitle,
    required this.groupEventsTitle,
    required this.groupEventsSubtitle,
    required this.groupCrashesTitle,
    required this.groupCrashesSubtitle,
    required this.groupAnrTitle,
    required this.groupAnrSubtitle,
    required this.groupMockTitle,
    required this.groupMockSubtitle,
    required this.groupLifecycleTitle,
    required this.groupLifecycleSubtitle,
    required this.groupRecompositionTitle,
    required this.groupRecompositionSubtitle,
    required this.groupLeaksTitle,
    required this.groupLeaksSubtitle,
    required this.groupLogcatTitle,
    required this.groupLogcatSubtitle,
    required this.networkSection,
    required this.networkSubtitle,
    required this.networkOff,
    required this.networkFast4g,
    required this.networkSlow3g,
    required this.networkHighLatency,
    required this.networkServer500,
    required this.networkOffline,
    required this.deviceStudioSection,
    required this.deviceStudioTitle,
    required this.deviceStudioSubtitle,
    required this.deviceStudioAction,
  });

  static const SettingsStrings english = SettingsStrings._(
    language: AppTraceLanguage.english,
    appearanceSection: 'Appearance',
    themeTitle: 'Theme',
    languageTitle: 'Language',
    compactDensityTitle: 'Compact Feed Density',
    themeSubtitle: 'Switch light or dark inspector UI',
    languageSubtitle: 'Display language for AppTrace UI',
    compactDensitySubtitle: 'Condense rows to 1-line path + metrics',
    permissionsSection: 'Permissions & Overlay',
    notificationsTitle: 'Recording Notification',
    notificationsSubtitle: 'POST_NOTIFICATIONS • Live shade summary',
    permissionAllowed: 'GRANTED',
    permissionOff: 'OFF',
    persistentNotificationTitle: 'Persistent Notification',
    vibrationTitle: 'Vibrate on Crash / ANR',
    bubbleTitle: 'Floating Launcher Bubble',
    bubbleSubtitle: 'Display over other apps (SYSTEM_ALERT_WINDOW)',
    bubbleNeedsPermissions: 'NEEDS PERMISSIONS',
    bubbleNeedsNotification: 'NEEDS NOTIFICATION',
    bubbleNeedsOverlay: 'NEEDS OVERLAY',
    grantOverlayPermission: 'Grant overlay permission',
    bubbleHeight: 'Bubble Height',
    bubbleNote:
        'Uses Android 11+ Bubbles (enable Bubbles under Notifications → Manage). '
        'Falls back to full screen if disabled.',
    autoCloseBubble: 'Auto-close bubble on app close',
    persistentNotificationSubtitle: 'Live HTTP & crash count in shade',
    vibrationSubtitle: 'Haptic alert on crash or ANR capture',
    dismiss: 'Dismiss',
    bubbleSmall: 'Small',
    bubbleMedium: 'Medium',
    bubbleLarge: 'Large',
    securitySection: 'Security & Biometrics',
    biometricTitle: 'Fingerprint & Face Lock',
    biometricSubtitle: 'Require BiometricPrompt to open AppTrace',
    unlockGracePeriod: 'Re-lock Time Delay',
    unlockGraceSubtitle: 'Grace period after leaving AppTrace',
    viewLockScreen: 'View lock screen & prompt',
    blockScreenshotsTitle: 'Block Screenshots',
    blockScreenshotsSubtitle: 'Enable FLAG_SECURE on inspector screens',
    capturePrivacySection: 'Capture & Privacy',
    anrThresholdTitle: 'ANR Watchdog Threshold',
    anrThresholdSubtitle: 'Capture main thread stalls longer than',
    logRetentionTitle: 'Log Retention',
    logRetentionSubtitle:
        'Keep cached logs & crashes across restarts, auto-clear after',
    redactHeadersTitle: 'Redacted Headers',
    confirmClearTitle: 'Skip clear feed confirmation',
    confirmClearSubtitle: 'Clear feed immediately without confirmation',
    groupingSection: 'Grouping',
    groupingSubtitle:
        'Choose which logs and screens collapse into expandable cards',
    groupHttpTitle: 'API Endpoints (HTTP)',
    groupHttpSubtitle: 'Combine calls with the same method and path',
    groupEventsTitle: 'Events',
    groupEventsSubtitle: 'Combine events with the same name and source',
    groupCrashesTitle: 'Crashes',
    groupCrashesSubtitle: 'Combine crashes with the same exception title',
    groupAnrTitle: 'ANRs',
    groupAnrSubtitle: 'Combine ANR reports with the same title',
    groupMockTitle: 'Mock Rules',
    groupMockSubtitle:
        'Combine mock rules for the same endpoint path (on by default)',
    groupLifecycleTitle: 'Lifecycle Screens',
    groupLifecycleSubtitle: 'Combine transitions for the same Activity, Fragment, or Compose screen',
    groupRecompositionTitle: 'Compose Recompositions',
    groupRecompositionSubtitle:
        'Combine composables under the same screen or file',
    groupLeaksTitle: 'Memory Leaks',
    groupLeaksSubtitle: 'Combine leak warnings for the same retained class',
    groupLogcatTitle: 'Logcat',
    groupLogcatSubtitle:
        'Combine log entries with the same tag into expandable cards',
    networkSection: 'Network Simulation',
    networkSubtitle: 'Throttle latency or simulate offline / 500 errors on every OkHttp call',
    networkOff: 'Off',
    networkFast4g: '4G',
    networkSlow3g: 'Slow 3G',
    networkHighLatency: '3s Lag',
    networkServer500: 'HTTP 500',
    networkOffline: 'Offline',
    deviceStudioSection: 'AppTrace Device Studio',
    deviceStudioTitle: 'Open Device Studio',
    deviceStudioSubtitle: 'Logcat, Memory Leaks & Live Profiler',
    deviceStudioAction: 'Open',
  );

  static const SettingsStrings bangla = SettingsStrings._(
    language: AppTraceLanguage.bangla,
    appearanceSection: 'অ্যাপিয়ারেন্স',
    themeTitle: 'থিম',
    languageTitle: 'ভাষা',
    compactDensityTitle: 'কমপ্যাক্ট ফিড',
    themeSubtitle: 'ইনস্পেক্টর UI-এর হালকা বা গাঢ় থিম বেছে নিন',
    languageSubtitle: 'AppTrace UI-এর প্রদর্শন ভাষা',
    compactDensitySubtitle: 'সারিগুলো এক লাইনের পাথ ও মেট্রিকে সংক্ষিপ্ত করুন',
    permissionsSection: 'পারমিশন ও ওভারলে',
    notificationsTitle: 'রেকর্ডিং নোটিফিকেশন',
    notificationsSubtitle: 'POST_NOTIFICATIONS • লাইভ শেড সারাংশ',
    permissionAllowed: 'অনুমোদিত',
    permissionOff: 'বন্ধ',
    persistentNotificationTitle: 'স্থায়ী নোটিফিকেশন',
    vibrationTitle: 'ক্র্যাশ / ANR-এ ভাইব্রেশন',
    bubbleTitle: 'ফ্লোটিং লঞ্চার বাবল',
    bubbleSubtitle: 'অন্য অ্যাপের ওপর প্রদর্শন (SYSTEM_ALERT_WINDOW)',
    bubbleNeedsPermissions: 'পারমিশন প্রয়োজন',
    bubbleNeedsNotification: 'নোটিফিকেশন পারমিশন প্রয়োজন',
    bubbleNeedsOverlay: 'ওভারলে পারমিশন প্রয়োজন',
    grantOverlayPermission: 'ওভারলে পারমিশন দিন',
    bubbleHeight: 'বাবলের উচ্চতা',
    bubbleNote:
        'Android 11+ বাবল ব্যবহার করে (Notifications → Manage থেকে বাবল চালু করুন)। '
        'বন্ধ থাকলে ফুল স্ক্রিন খুলবে।',
    autoCloseBubble: 'অ্যাপ বন্ধ হলে বাবল বন্ধ করুন',
    persistentNotificationSubtitle: 'শেডে লাইভ HTTP ও ক্র্যাশের সংখ্যা',
    vibrationSubtitle: 'ক্র্যাশ বা ANR ক্যাপচারে হ্যাপটিক অ্যালার্ট',
    dismiss: 'বন্ধ করুন',
    bubbleSmall: 'ছোট',
    bubbleMedium: 'মাঝারি',
    bubbleLarge: 'বড়',
    securitySection: 'নিরাপত্তা ও বায়োমেট্রিক্স',
    biometricTitle: 'বায়োমেট্রিক লক',
    biometricSubtitle: 'AppTrace খুলতে BiometricPrompt প্রয়োজন',
    unlockGracePeriod: 'পুনরায় লক হওয়ার বিলম্ব',
    unlockGraceSubtitle: 'AppTrace ছাড়ার পর গ্রেস পিরিয়ড',
    viewLockScreen: 'লক স্ক্রিন ও প্রম্পট দেখুন',
    blockScreenshotsTitle: 'স্ক্রিনশট ব্লক করুন',
    blockScreenshotsSubtitle: 'ইনস্পেক্টর স্ক্রিনে FLAG_SECURE চালু করুন',
    capturePrivacySection: 'ক্যাপচার ও প্রাইভেসি',
    anrThresholdTitle: 'ANR ওয়াচডগ থ্রেশহোল্ড',
    anrThresholdSubtitle:
        'এর চেয়ে বেশি সময় ধরে থামা মেইন থ্রেড ক্যাপচার করুন',
    logRetentionTitle: 'লগ সংরক্ষণ',
    logRetentionSubtitle: 'রিস্টার্টের পরও ক্যাশ করা লগ ও ক্র্যাশ রাখুন, এরপর স্বয়ংক্রিয়ভাবে মুছুন',
    redactHeadersTitle: 'সংবেদনশীল হেডার আড়াল করুন',
    confirmClearTitle: 'ফিড মোছার নিশ্চিতকরণ এড়িয়ে যান',
    confirmClearSubtitle: 'নিশ্চিতকরণ ছাড়াই সঙ্গে সঙ্গে ফিড মুছুন',
    groupingSection: 'গ্রুপিং',
    groupingSubtitle:
        'কোন লগ ও স্ক্রিন এক্সপ্যান্ডেবল কার্ডে গ্রুপ হবে বেছে নিন',
    groupHttpTitle: 'API এন্ডপয়েন্ট (HTTP)',
    groupHttpSubtitle: 'একই মেথড ও পাথের কলগুলো একসাথে দেখান',
    groupEventsTitle: 'ইভেন্ট',
    groupEventsSubtitle: 'একই নাম ও সোর্সের ইভেন্টগুলো একসাথে দেখান',
    groupCrashesTitle: 'ক্র্যাশ',
    groupCrashesSubtitle: 'একই এক্সসেপশন শিরোনামের ক্র্যাশগুলো একসাথে দেখান',
    groupAnrTitle: 'ANR',
    groupAnrSubtitle: 'একই শিরোনামের ANR রিপোর্টগুলো একসাথে দেখান',
    groupMockTitle: 'মক রুল',
    groupMockSubtitle:
        'একই এন্ডপয়েন্ট পাথের মক রুলগুলো একসাথে দেখান (ডিফল্টভাবে চালু)',
    groupLifecycleTitle: 'লাইফসাইকেল স্ক্রিন',
    groupLifecycleSubtitle:
        'একই Activity, Fragment বা Compose স্ক্রিনের ইভেন্ট একসাথে দেখান',
    groupRecompositionTitle: 'Compose রিকম্পোজিশন',
    groupRecompositionSubtitle:
        'একই স্ক্রিন বা ফাইলের composable-গুলো এক কার্ডে দেখান',
    groupLeaksTitle: 'মেমোরি লিক',
    groupLeaksSubtitle: 'একই ক্লাসের লিক রিপোর্টগুলো একসাথে দেখান',
    groupLogcatTitle: 'লগক্যাট',
    groupLogcatSubtitle: 'একই ট্যাগের লগগুলো এক্সপ্যান্ডেবল কার্ডে দেখান',
    networkSection: 'নেটওয়ার্ক সিমুলেশন',
    networkSubtitle: 'প্রতিটি OkHttp কলে ল্যাটেন্সি সীমিত করুন বা অফলাইন / 500 এরর সিমুলেট করুন',
    networkOff: 'বন্ধ',
    networkFast4g: '4G',
    networkSlow3g: 'ধীর 3G',
    networkHighLatency: '3s ল্যাগ',
    networkServer500: 'HTTP 500',
    networkOffline: 'অফলাইন',
    deviceStudioSection: 'AppTrace ডিভাইস স্টুডিও',
    deviceStudioTitle: 'ডিভাইস স্টুডিও খুলুন',
    deviceStudioSubtitle: 'লগক্যাট, মেমোরি লিক ও লাইভ প্রোফাইলার',
    deviceStudioAction: 'খুলুন',
  );

  bool get _isBangla => language == AppTraceLanguage.bangla;

  String groupingCount(int on, int total) =>
      _isBangla ? '$on/$total চালু' : '$on/$total on';

  String seconds(int n) => _isBangla ? '$nসে' : '${n}s';

  String minutes(int n) => _isBangla ? '$nমি' : '${n}m';

  String hours(int n) => _isBangla ? '$nঘ' : '${n}h';

  String durationSeconds(int n) {
    if (n < 60) return _isBangla ? '$nসে' : '$n s';
    return durationMinutes(n ~/ 60);
  }

  String durationMinutes(int n) {
    if (n >= 60 && n % 60 == 0) {
      return _isBangla ? '${n ~/ 60}ঘ' : '${n ~/ 60} hr';
    }
    return _isBangla ? '$nমি' : '$n min';
  }

  /// Formats milliseconds with thousands separators, e.g. `180,000 ms`.
  String milliseconds(int ms) {
    final digits = ms.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '$buffer ms';
  }

  String networkModeLabel(NetworkSimulationMode mode) => switch (mode) {
    NetworkSimulationMode.none => networkOff,
    NetworkSimulationMode.fast4g => networkFast4g,
    NetworkSimulationMode.slow3g => networkSlow3g,
    NetworkSimulationMode.highLatency => networkHighLatency,
    NetworkSimulationMode.server500 => networkServer500,
    NetworkSimulationMode.offline => networkOffline,
  };

  String bubbleSizeLabel(BubbleSize size) => switch (size) {
    BubbleSize.small => bubbleSmall,
    BubbleSize.medium => bubbleMedium,
    BubbleSize.large => bubbleLarge,
  };

  /// Returns localized settings strings for [language].
  static SettingsStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }
}
