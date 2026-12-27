import 'package:apptrace_flutter/src/domain/model/inspector_settings.dart';

/// Logcat tab strings, ported from `apptrace-android`'s `apptrace_studio_logcat_*`
/// and `apptrace_message_copied_format` resources.
class LogcatStrings {
  const LogcatStrings._({
    required this.searchHint,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.clearTitle,
    required this.clear,
    required this.copy,
    required this.clearMessageTemplate,
    required this.copiedTemplate,
  });

  final String searchHint;
  final String emptyTitle;
  final String emptySubtitle;
  final String clearTitle;
  final String clear;
  final String copy;
  final String clearMessageTemplate;
  final String copiedTemplate;

  static const LogcatStrings english = LogcatStrings._(
    searchHint: 'Filter by tag or message…',
    emptyTitle: 'No Logcat Entries',
    emptySubtitle:
        'Logs printed by this app (Log.d / i / w / e) will appear here live.',
    clearTitle: 'Clear Logcat?',
    clear: 'Clear',
    copy: 'Copy',
    clearMessageTemplate:
        'This will remove all %d captured Logcat entries from the viewer.',
    copiedTemplate: '%s copied',
  );

  static const LogcatStrings bangla = LogcatStrings._(
    searchHint: 'ট্যাগ বা মেসেজ দিয়ে খুঁজুন…',
    emptyTitle: 'কোনো লগক্যাট এন্ট্রি নেই',
    emptySubtitle: 'এই অ্যাপের লগ (Log.d / i / w / e) এখানে লাইভ দেখা যাবে।',
    clearTitle: 'লগক্যাট মুছবেন?',
    clear: 'মুছুন',
    copy: 'কপি',
    clearMessageTemplate: 'ভিউয়ার থেকে সংরক্ষিত সব %dটি লগক্যাট এন্ট্রি মুছে যাবে।',
    copiedTemplate: '%s কপি হয়েছে',
  );

  static LogcatStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String clearMessage(int count) =>
      clearMessageTemplate.replaceFirst('%d', '$count');

  String copied(String label) => copiedTemplate.replaceFirst('%s', label);
}
