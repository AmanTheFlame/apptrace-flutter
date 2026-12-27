import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/feature/devtools/tools/background_jobs_registry.dart';

void main() {
  tearDown(BackgroundJobsRegistry.clear);

  test('merges status history and details for the same job', () {
    BackgroundJobsRegistry.record(
      BackgroundJobRecord(
        id: 'wm_1',
        name: 'UploadWorker',
        status: BackgroundJobStatus.enqueued,
        source: 'WorkManager',
        details: const {'Work ID': '1'},
      ),
    );
    BackgroundJobsRegistry.record(
      BackgroundJobRecord(
        id: 'wm_1',
        name: 'UploadWorker',
        status: BackgroundJobStatus.running,
        retryCount: 1,
        details: const {'Progress': '50%'},
      ),
    );

    final jobs = BackgroundJobsRegistry.jobs;
    expect(jobs, hasLength(1));
    final job = jobs.single;
    expect(job.status, BackgroundJobStatus.running);
    expect(job.details, {'Work ID': '1', 'Progress': '50%'});
    expect(job.logs, hasLength(2));
    expect(job.logs[0], contains('[ENQUEUED]'));
    expect(job.logs[1], contains('[RUNNING]'));
  });

  test('clear removes every recorded job', () {
    BackgroundJobsRegistry.record(
      BackgroundJobRecord(
        id: 'custom_1',
        name: 'Sync',
        status: BackgroundJobStatus.succeeded,
      ),
    );

    BackgroundJobsRegistry.clear();

    expect(BackgroundJobsRegistry.jobs, isEmpty);
  });
}
