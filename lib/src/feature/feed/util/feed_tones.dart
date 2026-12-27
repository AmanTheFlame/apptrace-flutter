import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/feed_strings.dart';
import 'package:apptrace_flutter/src/feature/inspector/mvi/inspector_state.dart';

/// Selection key for a network log, shared with the delete flow.
String feedLogKey(String id) => 'log_$id';

/// Selection key for a trace event, shared with the delete flow.
String feedEventKey(String id) => 'ev_$id';

/// Selection key for any feed item.
String feedItemSelectionKey(UnifiedFeedItem item) => switch (item) {
  NetworkFeedItem(:final log) => feedLogKey(log.id),
  EventFeedItem(:final event) => feedEventKey(event.id),
};

/// Raw item id used for seen tracking.
String feedItemId(UnifiedFeedItem item) => switch (item) {
  NetworkFeedItem(:final log) => log.id,
  EventFeedItem(:final event) => event.id,
};

/// Status tone for HTTP rows (Android `NetworkFeedCard` tone rules).
AppTraceTone networkTone(NetworkLog log) {
  final code = log.statusCode;
  if (log.error != null || (code != null && code >= 500)) {
    return AppTraceTone.error;
  }
  if (code != null && code >= 400) return AppTraceTone.warning;
  if (code != null && code >= 200 && code < 300) return AppTraceTone.success;
  return AppTraceTone.info;
}

/// Status badge text for HTTP rows: status code, else localized error, else `...`.
String networkBadge(NetworkLog log, FeedStrings strings) =>
    log.statusCode?.toString() ??
    (log.error != null ? strings.statusError : '...');

/// Tone for crash, ANR, and event rows.
AppTraceTone eventTone(TraceEvent event) => switch (event.type) {
  TraceEventType.crash => AppTraceTone.error,
  TraceEventType.anr => AppTraceTone.error,
  TraceEventType.event => AppTraceTone.info,
};

/// Row fill: selected tint, otherwise the page surface (compact mockup rows).
Color feedRowBackground(AppTracePalette palette, {required bool isSelected}) {
  if (isSelected) {
    return palette.primary.withValues(alpha: palette.isDark ? 0.22 : 0.10);
  }
  return palette.surface;
}

/// Divider between feed rows (`divide-outline-variant/60`).
Color feedRowDividerColor(AppTracePalette palette) =>
    palette.outlineVariant.withValues(alpha: 0.6);

/// Compact status/badge text: 14px title with tabular figures.
TextStyle feedCompactBadgeStyle(Color color) =>
    AppTraceTokens.titleMd(color)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Compact meta line: 12px body text with tabular figures.
TextStyle feedCompactMetaStyle(Color color) =>
    AppTraceTokens.bodySm(color)
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

/// Event badge clipped to five characters, as in Android `EventFeedCard`.
String eventBadge(TraceEvent event) {
  final label = event.badgeLabel;
  return label.length > 5 ? label.substring(0, 5) : label;
}
