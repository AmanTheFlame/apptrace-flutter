import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import '../widget_rebuild_tracker.dart';
import 'background_jobs_registry.dart';

/// Builds a single shareable Markdown bug snapshot bundling device/runtime
/// info, recent network logs, recent events/crashes, widget rebuild hotspots,
/// and background jobs.
class BugSnapshotBuilder {
  BugSnapshotBuilder._();

  static String buildMarkdown({
    required Map<String, String> deviceInfo,
    required List<NetworkLog> logs,
    required List<TraceEvent> events,
    List<WidgetRebuildEntry> rebuilds = const [],
    List<BackgroundJobRecord> jobs = const [],
    int maxItems = 20,
  }) {
    final buf = StringBuffer();
    buf.writeln('## AppTrace Device Report');
    for (final entry in deviceInfo.entries) {
      buf.writeln('- **${entry.key}:** ${entry.value}');
    }

    final limitedLogs = logs.take(maxItems).toList(growable: false);
    buf.writeln();
    buf.writeln('## Recent Network Calls (${limitedLogs.length} / ${logs.length})');
    if (limitedLogs.isEmpty) {
      buf.writeln('- None');
    } else {
      for (final log in limitedLogs) {
        final status = log.statusCode?.toString() ?? (log.error ?? 'PENDING');
        buf.writeln(
          '- `${log.method}` ${log.path} → **$status** (${log.durationMs ?? 0}ms)',
        );
      }
    }

    final limitedEvents = events.take(maxItems).toList(growable: false);
    buf.writeln();
    buf.writeln(
      '## Recent Events / Crashes (${limitedEvents.length} / ${events.length})',
    );
    if (limitedEvents.isEmpty) {
      buf.writeln('- None');
    } else {
      for (final ev in limitedEvents) {
        buf.writeln('- [${ev.badgeLabel}] **${ev.title}** ${ev.subtitle}');
      }
    }

    if (rebuilds.isNotEmpty) {
      buf.writeln();
      buf.writeln('## Widget Rebuild Hotspots');
      for (final entry in rebuilds.take(10)) {
        final tagSuffix = entry.tag.isEmpty ? '' : ' (${entry.tag})';
        buf.writeln('- **${entry.name}**$tagSuffix: ${entry.count} rebuilds');
      }
    }

    if (jobs.isNotEmpty) {
      buf.writeln();
      buf.writeln('## Background Jobs (${jobs.take(maxItems).length})');
      for (final job in jobs.take(maxItems)) {
        final err = job.lastError == null ? '' : ' — ${job.lastError}';
        buf.writeln(
          '- [${job.status.label}] ${job.name} (retries: ${job.retryCount})$err',
        );
      }
    }

    return buf.toString().trimRight();
  }
}
