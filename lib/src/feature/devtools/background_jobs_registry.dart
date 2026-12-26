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

/// Snapshot of a single background job (WorkManager, isolate, cron, sync).
class BackgroundJobRecord {
  final String id;
  final String name;
  final BackgroundJobStatus status;
  final int retryCount;
  final String? lastError;
  final DateTime updatedAt;

  BackgroundJobRecord({
    required this.id,
    required this.name,
    required this.status,
    this.retryCount = 0,
    this.lastError,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();
}

/// Dependency-free registry for inspecting background jobs on-device.
class BackgroundJobsRegistry {
  BackgroundJobsRegistry._();

  static const int _maxJobs = 100;
  static final ValueNotifier<List<BackgroundJobRecord>> notifier =
      ValueNotifier<List<BackgroundJobRecord>>(const []);

  static List<BackgroundJobRecord> get jobs => notifier.value;

  static void record(BackgroundJobRecord job) {
    final next = <BackgroundJobRecord>[
      job,
      ...notifier.value.where((item) => item.id != job.id),
    ];
    notifier.value = List<BackgroundJobRecord>.unmodifiable(
      next.length > _maxJobs ? next.sublist(0, _maxJobs) : next,
    );
  }

  static void clear() {
    notifier.value = const [];
  }
}
