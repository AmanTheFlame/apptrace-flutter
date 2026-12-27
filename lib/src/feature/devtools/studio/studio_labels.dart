import '../../../domain/model/inspector_settings.dart';

/// Device Studio labels mirroring `apptrace_studio_*` strings in Android core/ui.
class StudioLabels {
  final String logcat;
  final String leaks;
  final String profiler;
  final String compose;
  final String lifecycle;
  final String tools;
  final String screens;
  final String more;
  final String search;
  final String closeSearch;
  final String clear;

  const StudioLabels({
    required this.logcat,
    required this.leaks,
    required this.profiler,
    required this.compose,
    required this.lifecycle,
    required this.tools,
    required this.screens,
    required this.more,
    required this.search,
    required this.closeSearch,
    required this.clear,
  });

  static const StudioLabels english = StudioLabels(
    logcat: 'Logcat',
    leaks: 'Leaks',
    profiler: 'Profiler',
    compose: 'Compose',
    lifecycle: 'Lifecycle',
    tools: 'Tools',
    screens: 'Screens',
    more: 'More',
    search: 'Search',
    closeSearch: 'Close search',
    clear: 'Clear',
  );

  static const StudioLabels bangla = StudioLabels(
    logcat: 'লগক্যাট',
    leaks: 'লিকস',
    profiler: 'প্রোফাইলার',
    compose: 'কম্পোজ',
    lifecycle: 'লাইফসাইকেল',
    tools: 'টুলস',
    screens: 'স্ক্রিন',
    more: 'আরও',
    search: 'খুঁজুন',
    closeSearch: 'সার্চ বন্ধ করুন',
    clear: 'মুছুন',
  );

  static StudioLabels of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;
}
