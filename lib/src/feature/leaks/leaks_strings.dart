import 'package:apptrace_flutter/src/domain/model/inspector_settings.dart';

/// Leaks tab strings, ported from `apptrace-android`'s `apptrace_leaks_*`
/// resources and the Leaks tab labels.
class LeaksStrings {
  const LeaksStrings._({
    required this.checkNow,
    required this.clear,
    required this.copy,
    required this.retained,
    required this.leakBadge,
    required this.reportLabel,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.watchingTemplate,
    required this.heapTemplate,
    required this.copiedTemplate,
  });

  static const String pluginKey = 'leaks';
  static const String pluginLabel = 'Leaks';
  static const String pluginDescription =
      'Detects destroyed Activities retained in memory after GC.';

  final String checkNow;
  final String clear;
  final String copy;
  final String retained;
  final String leakBadge;
  final String reportLabel;
  final String emptyTitle;
  final String emptySubtitle;
  final String watchingTemplate;
  final String heapTemplate;
  final String copiedTemplate;

  static const LeaksStrings english = LeaksStrings._(
    checkNow: 'Check Now',
    clear: 'Clear',
    copy: 'Copy',
    retained: 'RETAINED',
    leakBadge: 'LEAK',
    reportLabel: 'Leak Report',
    emptyTitle: 'No Memory Leaks Detected',
    emptySubtitle:
        'Destroyed Activities are watched automatically. Navigate around the app and tap Check Now anytime.',
    watchingTemplate: 'Watching %s · %s leaks',
    heapTemplate: '%s MB heap',
    copiedTemplate: '%s copied',
  );

  static const LeaksStrings bangla = LeaksStrings._(
    checkNow: 'Check Now',
    clear: 'মুছুন',
    copy: 'কপি',
    retained: 'আটকে আছে',
    leakBadge: 'লিক',
    reportLabel: 'লিক রিপোর্ট',
    emptyTitle: 'কোনো মেমরি লিক পাওয়া যায়নি',
    emptySubtitle:
        'নষ্ট হওয়া অ্যাক্টিভিটি স্বয়ংক্রিয়ভাবে পর্যবেক্ষণ করা হয়। অ্যাপে ঘুরে যেকোনো সময় Check Now ট্যাপ করুন।',
    watchingTemplate: 'পর্যবেক্ষণ করা হচ্ছে %s · %s লিক',
    heapTemplate: '%s MB হিপ',
    copiedTemplate: '%s কপি হয়েছে',
  );

  static LeaksStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String watchingTitle(int watchingCount, int leakCount) => watchingTemplate
      .replaceFirst('%s', '$watchingCount')
      .replaceFirst('%s', '$leakCount');

  String heapDetail(int heapUsedMb) =>
      heapTemplate.replaceFirst('%s', '$heapUsedMb');

  String copied(String label) => copiedTemplate.replaceFirst('%s', label);
}
