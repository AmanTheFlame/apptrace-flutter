import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Formats a timestamp as local `HH:mm:ss.SSS`.
String formatLifecycleTime(int timestampMillis) {
  final time = DateTime.fromMillisecondsSinceEpoch(timestampMillis);
  String two(int value) => value.toString().padLeft(2, '0');
  final millis = time.millisecond.toString().padLeft(3, '0');
  return '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.$millis';
}

/// Badge color for an event name (Android `LifecycleEventRow`).
Color lifecycleBadgeColor(AppTracePalette palette, String event) {
  return switch (event) {
    'RESUMED' => palette.success,
    'DESTROYED' => palette.error,
    'PAUSED' || 'STOPPED' => palette.warning,
    _ => palette.primary,
  };
}

/// Accent color for an event filter chip (Android `LifecycleFilterRow`).
Color lifecycleFilterAccent(AppTracePalette palette, String event) {
  return switch (event) {
    'CREATED' || 'RESUMED' => palette.success,
    'PAUSED' || 'STOPPED' => palette.warning,
    'DESTROYED' => palette.error,
    _ => palette.primary,
  };
}

/// Monospace text style used across the lifecycle tab.
TextStyle lifecycleMonoStyle({
  required Color color,
  required double fontSize,
  FontWeight fontWeight = FontWeight.normal,
}) {
  return TextStyle(
    fontFamilyFallback: AppTraceTokens.monoFallback,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
  );
}
