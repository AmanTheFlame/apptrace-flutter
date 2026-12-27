import 'package:apptrace_flutter/src/domain/model/inspector_settings.dart';

/// Lifecycle tab strings, mirroring the `apptrace_studio_lifecycle_*` resources.
class LifecycleStrings {
  const LifecycleStrings._({
    required this.tab,
    required this.searchHint,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.clearTitle,
    required this.clearMessageTemplate,
    required this.copiedTemplate,
    required this.fullNameLabel,
    required this.timestampLabel,
    required this.durationLabel,
    required this.copyDetails,
  });

  final String tab;
  final String searchHint;
  final String emptyTitle;
  final String emptySubtitle;
  final String clearTitle;
  final String clearMessageTemplate;
  final String copiedTemplate;
  final String fullNameLabel;
  final String timestampLabel;
  final String durationLabel;
  final String copyDetails;

  static const LifecycleStrings english = LifecycleStrings._(
    tab: 'Lifecycle',
    searchHint: 'Filter by Activity or state…',
    emptyTitle: 'No Lifecycle Events',
    emptySubtitle:
        'Activity transitions (created, resumed, paused, stopped, destroyed) appear here automatically.',
    clearTitle: 'Clear lifecycle events?',
    clearMessageTemplate:
        'This will permanently remove all %d captured Activity lifecycle events.',
    copiedTemplate: '%s copied',
    fullNameLabel: 'Full Name',
    timestampLabel: 'Timestamp',
    durationLabel: 'Foreground Duration',
    copyDetails: 'Copy Details',
  );

  static const LifecycleStrings bangla = LifecycleStrings._(
    tab: 'লাইফসাইকেল',
    searchHint: 'অ্যাক্টিভিটি বা স্টেট দিয়ে খুঁজুন…',
    emptyTitle: 'কোনো লাইফসাইকেল ইভেন্ট নেই',
    emptySubtitle:
        'অ্যাক্টিভিটি পরিবর্তন (created, resumed, paused, stopped, destroyed) এখানে স্বয়ংক্রিয়ভাবে দেখা যাবে।',
    clearTitle: 'লাইফসাইকেল ইভেন্ট মুছবেন?',
    clearMessageTemplate:
        'সংরক্ষিত সব %dটি অ্যাক্টিভিটি লাইফসাইকেল ইভেন্ট স্থায়ীভাবে মুছে যাবে।',
    copiedTemplate: '%s কপি হয়েছে',
    fullNameLabel: 'Full Name',
    timestampLabel: 'Timestamp',
    durationLabel: 'Foreground Duration',
    copyDetails: 'Copy Details',
  );

  static LifecycleStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String clearMessage(int count) =>
      clearMessageTemplate.replaceFirst('%d', '$count');

  String copied(String label) => copiedTemplate.replaceFirst('%s', label);
}
