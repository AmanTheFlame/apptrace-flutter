import 'package:flutter/material.dart';

import '../devtools_strings.dart';
import 'studio_labels.dart';

/// Device Studio tabs in Android Studio order.
enum StudioTab {
  logcat(Icons.terminal_rounded, supportsSearch: true, supportsClear: true),
  leaks(Icons.bug_report_rounded),
  profiler(Icons.speed_rounded),
  compose(Icons.speed_rounded, supportsSearch: true, supportsClear: true),
  lifecycle(Icons.timeline_rounded, supportsSearch: true, supportsClear: true),
  tools(Icons.devices_rounded),
  screens(Icons.layers_rounded, supportsSearch: true, supportsClear: true);

  final IconData icon;
  final bool supportsSearch;
  final bool supportsClear;

  const StudioTab(
    this.icon, {
    this.supportsSearch = false,
    this.supportsClear = false,
  });

  String description(DevtoolsStrings strings) => switch (this) {
    StudioTab.logcat => strings.descLogcat,
    StudioTab.leaks => strings.descLeaks,
    StudioTab.profiler => strings.descProfiler,
    StudioTab.compose => strings.descCompose,
    StudioTab.lifecycle => strings.descLifecycle,
    StudioTab.tools => strings.descTools,
    StudioTab.screens => strings.descScreens,
  };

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
