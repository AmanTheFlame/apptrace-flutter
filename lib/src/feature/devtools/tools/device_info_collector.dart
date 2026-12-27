import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Ordered device/build entries shown in the Device & Build Info card.
class DeviceEnvSnapshot {
  final List<(String, String)> entries;

  const DeviceEnvSnapshot({required this.entries});

  Map<String, String> toMap() => {
    for (final (key, value) in entries) key: value,
  };

  String toReportText() {
    final buf = StringBuffer('## AppTrace Device Report\n');
    for (final (key, value) in entries) {
      buf.writeln('- **$key:** $value');
    }
    return buf.toString().trimRight();
  }
}

/// Collects platform, display, locale, and process memory info for quick
/// on-device inspection and bug-report copy/paste.
class DeviceInfoCollector {
  DeviceInfoCollector._();

  static const double _androidBaseDpi = 160;
  static const int _bytesPerMb = 1024 * 1024;

  static DeviceEnvSnapshot collect(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;
    final dpr = mediaQuery.devicePixelRatio;
    final widthPx = (size.width * dpr).round();
    final heightPx = (size.height * dpr).round();
    final dpi = (dpr * _androidBaseDpi).round();
    final locale = Localizations.localeOf(context).toLanguageTag();

    return DeviceEnvSnapshot(
      entries: [
        ('Debuggable', kDebugMode.toString()),
        ('Platform', Platform.operatingSystem),
        ('OS', Platform.operatingSystemVersion),
        (
          'Screen',
          '${widthPx}x${heightPx}px (${size.width.round()}x${size.height.round()}dp, ${dpi}dpi)',
        ),
        ('Locale', locale),
        (
          'Process Memory',
          '${ProcessInfo.currentRss ~/ _bytesPerMb} MB / '
              '${ProcessInfo.maxRss ~/ _bytesPerMb} MB',
        ),
      ],
    );
  }

  /// Returns the trimmed deeplink URI, or `null` when blank or missing a scheme.
  static String? normalizeDeeplink(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || !trimmed.contains('://')) return null;
    return trimmed;
  }
}
