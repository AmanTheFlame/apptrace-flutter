import 'package:flutter/foundation.dart';

/// Execution status of a background job recorded in [BackgroundJobsRegistry].
enum BackgroundJobStatus {
  enqueued('ENQUEUED'),
  running('RUNNING'),
  succeeded('SUCCEEDED'),
  failed('FAILED'),
  cancelled('CANCELLED');

  final String label;
  const BackgroundJobStatus(this.label);
}

String _two(int value) => value.toString().padLeft(2, '0');

String _three(int value) => value.toString().padLeft(3, '0');

/// Formats a timestamp as `HH:mm:ss.SSS`, the log line prefix used by [BackgroundJobRecord].
String formatJobLogTime(DateTime time) =>
    '${_two(time.hour)}:${_two(time.minute)}:${_two(time.second)}.${_three(time.millisecond)}';

/// Formats a timestamp as `yyyy-MM-dd HH:mm:ss.SSS` for reports.
String formatJobReportTime(DateTime time) =>
    '${time.year}-${_two(time.month)}-${_two(time.day)} ${formatJobLogTime(time)}';

/// Snapshot of a single background job (WorkManager, JobScheduler, custom).
class BackgroundJobRecord {
  final String id;
  final String name;
  final BackgroundJobStatus status;
  final int retryCount;
  final String? lastError;
  final DateTime updatedAt;
  final String source;
  final Map<String, String> details;
  final List<String> logs;

  BackgroundJobRecord({
    required this.id,
    required this.name,
    required this.status,
    this.retryCount = 0,
    this.lastError,
    DateTime? updatedAt,
    this.source = 'Custom',
    this.details = const {},
    this.logs = const [],
  }) : updatedAt = updatedAt ?? DateTime.now();

  BackgroundJobRecord copyWith({
    Map<String, String>? details,
    List<String>? logs,
  }) {
    return BackgroundJobRecord(
      id: id,
      name: name,
      status: status,
      retryCount: retryCount,
      lastError: lastError,
      updatedAt: updatedAt,
      source: source,
      details: details ?? this.details,
      logs: logs ?? this.logs,
    );
  }

  /// Plain-text report copied from the worker detail sheet.
  String toReportText() {
    final err = lastError;
    final buf = StringBuffer()
      ..writeln('Background Job: $name')
      ..writeln('Source: $source')
      ..writeln('ID: $id')
      ..writeln('Status: ${status.label}')
      ..writeln('Retries: $retryCount')
      ..writeln('Updated: ${formatJobReportTime(updatedAt)}');
    if (err != null && err.trim().isNotEmpty) {
      buf.writeln('Last Error: $err');
    }
    if (details.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('Properties:');
      details.forEach((k, v) => buf.writeln('- $k: $v'));
    }
    if (logs.isNotEmpty) {
      buf
        ..writeln()
        ..writeln('Worker Logs:');
      for (final line in logs) {
        buf.writeln(line);
      }
    }
    return buf.toString().trimRight();
  }
}

/// Dependency-free registry for inspecting background jobs on-device.
class BackgroundJobsRegistry {
  BackgroundJobsRegistry._();

  static const int _maxJobs = 100;
  static const int _maxLogsPerJob = 50;
  static final ValueNotifier<List<BackgroundJobRecord>> notifier =
      ValueNotifier<List<BackgroundJobRecord>>(const []);

  static List<BackgroundJobRecord> get jobs => notifier.value;

  static void record(BackgroundJobRecord job) {
    BackgroundJobRecord? previous;
    for (final item in notifier.value) {
      if (item.id == job.id) {
        previous = item;
        break;
      }
    }
    final merged = mergeJobHistory(previous: previous, incoming: job);
    final next = <BackgroundJobRecord>[
      merged,
      ...notifier.value.where((item) => item.id != job.id),
    ];
    notifier.value = List<BackgroundJobRecord>.unmodifiable(
      next.length > _maxJobs ? next.sublist(0, _maxJobs) : next,
    );
  }

  /// Keeps earlier logs and details, appends a status log line when the
  /// status, retry count, or error changed, and caps the log history.
  static BackgroundJobRecord mergeJobHistory({
    required BackgroundJobRecord? previous,
    required BackgroundJobRecord incoming,
  }) {
    final timestamp = formatJobLogTime(incoming.updatedAt);
    final mergedLogs = <String>[];
    if (previous != null) mergedLogs.addAll(previous.logs);
    for (final entry in incoming.logs) {
      if (mergedLogs.isEmpty || mergedLogs.last != entry) {
        mergedLogs.add(entry);
      }
    }
    final statusChanged = previous == null ||
        previous.status != incoming.status ||
        previous.retryCount != incoming.retryCount ||
        previous.lastError != incoming.lastError;
    if (statusChanged) {
      final err = incoming.lastError;
      final errorSuffix =
          err != null && err.trim().isNotEmpty ? ' • $err' : '';
      mergedLogs.add(
        '$timestamp [${incoming.status.label}] attempts=${incoming.retryCount}$errorSuffix',
      );
    }
    final capped = mergedLogs.length > _maxLogsPerJob
        ? mergedLogs.sublist(mergedLogs.length - _maxLogsPerJob)
        : mergedLogs;
    return incoming.copyWith(
      details: {...?previous?.details, ...incoming.details},
      logs: capped,
    );
  }

  static void clear() {
    notifier.value = const [];
  }
}
