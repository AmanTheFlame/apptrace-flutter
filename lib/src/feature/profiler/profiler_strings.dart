import 'package:apptrace_flutter/src/domain/model/inspector_settings.dart';

/// Strings for the Profiler tab, ported from `apptrace-android`'s profiler
/// labels. Plugin metadata stays English and static.
class ProfilerStrings {
  const ProfilerStrings._({
    required this.frameRateLabel,
    required this.jvmHeapLabel,
    required this.nativeHeapLabel,
    required this.threadsLabel,
    required this.jvmHeapSubtitle,
    required this.nativeHeapSubtitle,
    required this.threadsSubtitle,
    required this.resetJank,
    required this.slowFramesTemplate,
  });

  static const String pluginKey = 'profiler';
  static const String pluginLabel = 'Profiler';
  static const String pluginDescription =
      'Live FPS, dropped frames, JVM/native heap, and thread count.';

  /// Shown for metrics that have no Flutter equivalent.
  static const String unavailableValue = '—';

  final String frameRateLabel;
  final String jvmHeapLabel;
  final String nativeHeapLabel;
  final String threadsLabel;
  final String jvmHeapSubtitle;
  final String nativeHeapSubtitle;
  final String threadsSubtitle;
  final String resetJank;
  final String slowFramesTemplate;

  static const ProfilerStrings english = ProfilerStrings._(
    frameRateLabel: 'Frame Rate',
    jvmHeapLabel: 'JVM Heap Memory',
    nativeHeapLabel: 'Native Heap Memory',
    threadsLabel: 'Active Threads',
    jvmHeapSubtitle: 'Managed Kotlin/Java allocations',
    nativeHeapSubtitle: 'Bitmaps, graphics, and NDK allocations',
    threadsSubtitle: 'Live threads inside this app process',
    resetJank: 'Reset Jank Counter',
    slowFramesTemplate: '%s slow frames (>20 ms) this session',
  );

  static const ProfilerStrings bangla = ProfilerStrings._(
    frameRateLabel: 'ফ্রেম রেট',
    jvmHeapLabel: 'JVM হিপ মেমরি',
    nativeHeapLabel: 'নেটিভ হিপ মেমরি',
    threadsLabel: 'সক্রিয় থ্রেড',
    jvmHeapSubtitle: 'ম্যানেজড Kotlin/Java অ্যালোকেশন',
    nativeHeapSubtitle: 'Bitmap, graphics ও NDK অ্যালোকেশন',
    threadsSubtitle: 'এই অ্যাপ প্রসেসের ভেতরের লাইভ থ্রেড',
    resetJank: 'জ্যাঙ্ক কাউন্টার রিসেট করুন',
    slowFramesTemplate: 'এই সেশনে %s টি ধীর ফ্রেম (>20 ms)',
  );

  static ProfilerStrings of(AppTraceLanguage language) =>
      language == AppTraceLanguage.bangla ? bangla : english;

  String fpsValue(int fps) => '$fps FPS';

  String slowFramesSubtitle(int droppedFrames) =>
      slowFramesTemplate.replaceFirst('%s', '$droppedFrames');
}

