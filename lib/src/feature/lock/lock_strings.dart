import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// English and Bangla copy for the biometric lock screen and its permissions
/// section. English mirrors the "Biometric Lock & Permissions" design mockup.
class LockStrings {
  final String screenTitle;
  final String backToSettings;
  final String verifyHeadline;
  final String verifySubtitle;
  final String relockDelayTemplate;
  final String relockImmediately;
  final String unitMinute;
  final String unitSecond;
  final String unlockWithBiometric;
  final String usePinOrPattern;
  final String noBiometricsHint;
  final String unsupportedPlatform;
  final String authReason;
  final String requiredPermissionsTitle;
  final String overlayTitle;
  final String overlayKey;
  final String overlayRequired;
  final String overlayBody;
  final String openOverlaySettings;
  final String notificationsTitle;
  final String notificationsKey;
  final String granted;
  final String required;
  final String notificationsOff;
  final String previewMeta;
  final String previewClear;
  final String previewTitle;
  final String previewRequestLine;
  final String previewNonceLine;

  const LockStrings._({
    required this.screenTitle,
    required this.backToSettings,
    required this.verifyHeadline,
    required this.verifySubtitle,
    required this.relockDelayTemplate,
    required this.relockImmediately,
    required this.unitMinute,
    required this.unitSecond,
    required this.unlockWithBiometric,
    required this.usePinOrPattern,
    required this.noBiometricsHint,
    required this.unsupportedPlatform,
    required this.authReason,
    required this.requiredPermissionsTitle,
    required this.overlayTitle,
    required this.overlayKey,
    required this.overlayRequired,
    required this.overlayBody,
    required this.openOverlaySettings,
    required this.notificationsTitle,
    required this.notificationsKey,
    required this.granted,
    required this.required,
    required this.notificationsOff,
    required this.previewMeta,
    required this.previewClear,
    required this.previewTitle,
    required this.previewRequestLine,
    required this.previewNonceLine,
  });

  static const LockStrings english = LockStrings._(
    screenTitle: 'Security & Permissions',
    backToSettings: 'Back to Settings',
    verifyHeadline: 'Verify Identity to Open AppTrace',
    verifySubtitle:
        'Use Fingerprint or Face Unlock to inspect HTTP tokens, mocks, and local database rows.',
    relockDelayTemplate: 'Re-lock delay: %s after background',
    relockImmediately: 'Re-lock delay: immediately after background',
    unitMinute: '%d min',
    unitSecond: '%d sec',
    unlockWithBiometric: 'Unlock with Fingerprint / Face',
    usePinOrPattern: 'Use Device PIN / Pattern',
    noBiometricsHint: 'No fingerprint or face is enrolled on this device.',
    unsupportedPlatform: 'Biometric lock is available on Android and iOS only.',
    authReason: 'Verify your identity to open AppTrace',
    requiredPermissionsTitle: 'Required Android Permissions',
    overlayTitle: 'Display Over Other Apps',
    overlayKey: 'SYSTEM_ALERT_WINDOW',
    overlayRequired: 'REQUIRED',
    overlayBody:
        'Allows the draggable AppTrace floating bubble to stay visible over your host app.',
    openOverlaySettings: 'Open Overlay Settings',
    notificationsTitle: 'Notifications (Android 13+)',
    notificationsKey: 'POST_NOTIFICATIONS',
    granted: 'GRANTED',
    required: 'REQUIRED',
    notificationsOff: 'OFF',
    previewMeta: 'Cockpit Stage • 8 • now',
    previewClear: 'CLEAR',
    previewTitle: 'Recording HTTP activity',
    previewRequestLine: '406 POST /authorization-server/oauth2/token',
    previewNonceLine: '200 POST /user-service/api/v1/device/nonce',
  );

  static const LockStrings bangla = LockStrings._(
    screenTitle: 'নিরাপত্তা ও পারমিশন',
    backToSettings: 'সেটিংসে ফিরে যান',
    verifyHeadline: 'AppTrace খুলতে পরিচয় যাচাই করুন',
    verifySubtitle:
        'HTTP টোকেন, মক ও লোকাল ডাটাবেস রো দেখতে ফিঙ্গারপ্রিন্ট বা ফেস আনলক ব্যবহার করুন।',
    relockDelayTemplate: 'পুনরায় লক বিলম্ব: ব্যাকগ্রাউন্ডের পর %s',
    relockImmediately: 'পুনরায় লক বিলম্ব: ব্যাকগ্রাউন্ডের পরপরই',
    unitMinute: '%d মিনিট',
    unitSecond: '%d সেকেন্ড',
    unlockWithBiometric: 'ফিঙ্গারপ্রিন্ট / ফেস দিয়ে আনলক করুন',
    usePinOrPattern: 'ডিভাইস PIN / প্যাটার্ন ব্যবহার করুন',
    noBiometricsHint: 'এই ডিভাইসে কোনো ফিঙ্গারপ্রিন্ট বা ফেস নিবন্ধিত নেই।',
    unsupportedPlatform: 'বায়োমেট্রিক লক শুধু Android ও iOS-এ পাওয়া যায়।',
    authReason: 'AppTrace খুলতে আপনার পরিচয় যাচাই করুন',
    requiredPermissionsTitle: 'প্রয়োজনীয় Android পারমিশন',
    overlayTitle: 'অন্য অ্যাপের উপরে প্রদর্শন',
    overlayKey: 'SYSTEM_ALERT_WINDOW',
    overlayRequired: 'প্রয়োজন',
    overlayBody:
        'আপনার হোস্ট অ্যাপের উপরে AppTrace ভাসমান বাবলটি দৃশ্যমান রাখতে দেয়।',
    openOverlaySettings: 'ওভারলে সেটিংস খুলুন',
    notificationsTitle: 'নোটিফিকেশন (Android 13+)',
    notificationsKey: 'POST_NOTIFICATIONS',
    granted: 'অনুমোদিত',
    required: 'প্রয়োজন',
    notificationsOff: 'বন্ধ',
    previewMeta: 'ককপিট স্টেজ • 8 • এখন',
    previewClear: 'মুছুন',
    previewTitle: 'HTTP কার্যকলাপ রেকর্ড হচ্ছে',
    previewRequestLine: '406 POST /authorization-server/oauth2/token',
    previewNonceLine: '200 POST /user-service/api/v1/device/nonce',
  );

  static LockStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String relockDelay(int graceSeconds) {
    if (graceSeconds <= 0) return relockImmediately;
    final duration = graceSeconds % 60 == 0
        ? unitMinute.replaceFirst('%d', '${graceSeconds ~/ 60}')
        : unitSecond.replaceFirst('%d', '$graceSeconds');
    return relockDelayTemplate.replaceFirst('%s', duration);
  }
}
