import 'package:flutter/material.dart';

import 'studio_labels.dart';

/// Device Studio tabs in Android Studio order.
enum StudioTab {
  logcat(
    Icons.terminal_rounded,
    'Live host-app logs filtered by level, tag, and message.',
    supportsSearch: true,
    supportsClear: true,
  ),
  leaks(
    Icons.bug_report_rounded,
    'Detects destroyed Activities retained in memory after GC.',
  ),
  profiler(
    Icons.speed_rounded,
    'Live FPS, dropped frames, JVM/native heap, and thread count.',
  ),
  compose(
    Icons.speed_rounded,
    'Tracks recomposition count, rate, and stability by composable name.',
    supportsSearch: true,
    supportsClear: true,
  ),
  lifecycle(
    Icons.timeline_rounded,
    'Records Activity lifecycle transitions and foreground durations.',
    supportsSearch: true,
    supportsClear: true,
  ),
  tools(
    Icons.devices_rounded,
    'Device/build info, deeplink launcher, file browser, flags, and layout snapshot.',
  ),
  screens(
    Icons.layers_rounded,
    'Lifecycle timeline (Activity, Fragment, Screen) and Compose recompositions.',
    supportsSearch: true,
    supportsClear: true,
  );

  final IconData icon;
  final String description;
  final bool supportsSearch;
  final bool supportsClear;

  const StudioTab(
    this.icon,
    this.description, {
    this.supportsSearch = false,
    this.supportsClear = false,
  });

  String label(StudioLabels labels) => switch (this) {
    StudioTab.logcat => labels.logcat,
    StudioTab.leaks => labels.leaks,
    StudioTab.profiler => labels.profiler,
    StudioTab.compose => labels.compose,
    StudioTab.lifecycle => labels.lifecycle,
    StudioTab.tools => labels.tools,
    StudioTab.screens => labels.screens,
  };
}
