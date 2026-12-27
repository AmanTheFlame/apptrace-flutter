import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/devtools/tools/app_file_browser.dart';
import 'package:apptrace_flutter/src/feature/devtools/tools/background_jobs_registry.dart';
import 'package:apptrace_flutter/src/feature/devtools/tools/bug_snapshot_builder.dart';
import 'package:apptrace_flutter/src/feature/devtools/tools/layout_inspector_helper.dart';

void main() {
  group('AppFileBrowser', () {
    late Directory root;

    setUp(() {
      root = Directory('.dart_tool/tools_helpers_test')
        ..createSync(recursive: true);
    });

    tearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });

    test('lists directories before files', () {
      File('${root.path}/b.txt').writeAsStringSync('b');
      Directory('${root.path}/a_dir').createSync();

      final entries = AppFileBrowser.listEntries(root);

      expect(entries.map((e) => e.name), ['a_dir', 'b.txt']);
      expect(entries.first.isDirectory, isTrue);
    });

    test('readPreview truncates long content', () {
      final file = File('${root.path}/long.txt')
        ..writeAsStringSync('0123456789');

      final preview = AppFileBrowser.readPreview(file, maxChars: 5);

      expect(preview, startsWith('01234'));
      expect(preview, contains('truncated'));
    });

    test('formatSize uses bytes, KB and MB', () {
      expect(AppFileBrowser.formatSize(512), '512 B');
      expect(AppFileBrowser.formatSize(2048), '2.0 KB');
      expect(AppFileBrowser.formatSize(1048576), '1.0 MB');
    });

    test('deleteEntry removes a subdirectory', () {
      final dir = Directory('${root.path}/cache')..createSync();
      File('${dir.path}/item.bin').writeAsStringSync('x');

      expect(AppFileBrowser.deleteEntry(dir.path), isTrue);

      expect(dir.existsSync(), isFalse);
    });
  });

  group('LayoutInspectorHelper', () {
    test('returns an empty tree when there is no root context', () {
      expect(LayoutInspectorHelper.captureTree(null), isEmpty);
    });
  });

  group('BackgroundJobsRegistry', () {
    tearDown(BackgroundJobsRegistry.clear);

    test('a second record with the same id replaces the first', () {
      BackgroundJobsRegistry.record(
        BackgroundJobRecord(
          id: 'job',
          name: 'First',
          status: BackgroundJobStatus.enqueued,
        ),
      );
      BackgroundJobsRegistry.record(
        BackgroundJobRecord(
          id: 'job',
          name: 'Second',
          status: BackgroundJobStatus.failed,
          lastError: 'boom',
        ),
      );

      expect(BackgroundJobsRegistry.jobs, hasLength(1));
      expect(BackgroundJobsRegistry.jobs.single.status, BackgroundJobStatus.failed);
      expect(BackgroundJobsRegistry.jobs.single.lastError, 'boom');
    });
  });

  group('BugSnapshotBuilder', () {
    test('bundles device info, network calls, events and failed jobs', () {
      final markdown = BugSnapshotBuilder.buildMarkdown(
        deviceInfo: const {'Platform': 'android'},
        logs: [
          NetworkLog(
            id: 'n1',
            method: 'GET',
            url: 'https://api.example.com/v1/users',
            requestTime: DateTime(2024),
            statusCode: 500,
            responseTime: DateTime(2024).add(const Duration(milliseconds: 420)),
          ),
        ],
        events: [
          TraceEvent(
            id: 'e1',
            type: TraceEventType.crash,
            title: 'IllegalStateException',
            subtitle: 'Checkout',
            timestamp: DateTime(2024),
          ),
        ],
        jobs: [
          BackgroundJobRecord(
            id: 'j1',
            name: 'UploadWorker',
            status: BackgroundJobStatus.failed,
            retryCount: 3,
            lastError: '500',
          ),
        ],
      );

      expect(markdown, contains('## AppTrace Device Report'));
      expect(markdown, contains('`GET` /v1/users → **500** (420ms)'));
      expect(markdown, contains('[CRASH] **IllegalStateException** Checkout'));
      expect(markdown, contains('[FAILED] UploadWorker (retries: 3) — 500'));
    });
  });
}
