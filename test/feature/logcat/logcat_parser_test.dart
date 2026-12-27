import 'package:apptrace_flutter/src/feature/logcat/logcat_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogcatParser', () {
    test('parseLine_standardLine_extractsFieldsAndPid', () {
      const line =
          '12-24 14:29:38.227 I/OkHttp(25508): --> GET https://api.example.com/v1/profile';
      final entry = LogcatParser.parseLine(id: 1, line: line, targetPid: 25508);
      expect(entry, isNotNull);
      expect(entry!.timestamp, '14:29:38.227');
      expect(entry.level, 'I');
      expect(entry.tag, 'OkHttp');
      expect(entry.pid, 25508);
      expect(entry.message, '--> GET https://api.example.com/v1/profile');
    });

    test('parseLine_paddedTagAndSpacedPid_matchesCleanly', () {
      const ashmem =
          '12-24 14:29:40.228 E/ashmem  ( 2959): Pinning is deprecated since Android Q.';
      const hwui = '12-24 14:29:40.239 W/HWUI    ( 2959): Unknown dataspace 0';

      final e1 = LogcatParser.parseLine(id: 1, line: ashmem, targetPid: 2959);
      final e2 = LogcatParser.parseLine(id: 2, line: hwui, targetPid: 2959);

      expect(e1, isNotNull);
      expect(e1!.tag, 'ashmem');
      expect(e1.level, 'E');
      expect(e1.pid, 2959);

      expect(e2, isNotNull);
      expect(e2!.tag, 'HWUI');
      expect(e2.level, 'W');
      expect(e2.pid, 2959);
    });

    test('parseLine_bracketedTag_matchesCleanly', () {
      const line =
          '12-24 15:02:48.474 D/VRI[AppTraceInspectorActivity](24654): getMiuiFreeformStackInfo';
      final entry = LogcatParser.parseLine(id: 3, line: line, targetPid: 24654);
      expect(entry, isNotNull);
      expect(entry!.tag, 'VRI[AppTraceInspectorActivity]');
      expect(entry.pid, 24654);
    });

    test('parseLine_mismatchedPid_returnsNull', () {
      const line = '12-24 14:29:38.227 D/OtherApp(9999): should be ignored';
      expect(
        LogcatParser.parseLine(id: 1, line: line, targetPid: 25508),
        isNull,
      );
    });

    test('parseLine_unparsedLineWithTargetPid_returnsNull', () {
      expect(
        LogcatParser.parseLine(
          id: 1,
          line: 'some random warning without pid',
          targetPid: 25508,
        ),
        isNull,
      );
      expect(
        LogcatParser.parseLine(
          id: 2,
          line: '--------- beginning of main',
          targetPid: 25508,
        ),
        isNull,
      );
    });

    test('parseLine_withoutTargetPid_allowsUnparsedFallback', () {
      final entry = LogcatParser.parseLine(
        id: 7,
        line: 'plain message',
        targetPid: null,
      );
      expect(entry, isNotNull);
      expect(entry!.tag, 'Logcat');
      expect(entry.message, 'plain message');
    });

    test('isSystemNoise_filtersFrameworkOemAndStudioTags', () {
      const noisyLines = [
        '12-24 15:02:48.368 D/ViewRootImplStubImpl(24654): onAnimationUpdate, value: 0.28',
        '12-24 15:02:48.474 I/MIUIInput(24654): [MotionEvent] ACTION_DOWN',
        '12-24 15:02:48.617 D/InsetsController(24654): show(ime(), fromIme=false)',
        '12-24 15:02:48.620 I/ImeTracker(24654): onRequestShow',
        '12-24 15:02:48.615 I/HandWritingStubImpl(24654): getCurrentKeyboardType: 1',
        '12-24 15:02:48.820 W/WindowOnBackDispatcher(24654): sendCancelIfRunning',
        '12-24 15:07:56.623 V/studio.deploy(25508): Applying transforms with cached classes',
        '12-24 15:07:56.000 D/AppScoutStateMachine(25508): state changed',
        '12-24 14:29:40.239 W/HWUI    (25508): Unknown dataspace 0',
      ];
      for (var i = 0; i < noisyLines.length; i++) {
        final entry = LogcatParser.parseLine(id: i, line: noisyLines[i]);
        expect(entry, isNotNull, reason: 'Expected parsed entry for: ${noisyLines[i]}');
        expect(
          LogcatParser.isSystemNoise(entry!),
          isTrue,
          reason: 'Expected noise=true for: ${entry.tag}',
        );
      }
    });

    test('isSystemNoise_filtersArtRuntimeMessages', () {
      const artLines = [
        '12-24 15:07:56.620 W/apptrace.sample(25508): hiddenapi: DexFile /data/data/...',
        '12-24 15:07:56.100 W/apptrace.sample(25508): Redefining intrinsic method java.lang.Thread.currentThread()',
        '12-24 14:29:41.202 W/apptrace.sample(25508): Method boolean Foo.bar() failed lock verification and will run slower.',
        '12-24 14:29:54.507 I/apptrace.sample(25508): Background concurrent mark compact GC freed 3326KB',
        '12-24 14:29:38.227 I/apptrace.sample(25508): Late-enabling -Xcheck:jni',
      ];
      for (var i = 0; i < artLines.length; i++) {
        final entry = LogcatParser.parseLine(id: i, line: artLines[i]);
        expect(entry, isNotNull);
        expect(
          LogcatParser.isSystemNoise(entry!),
          isTrue,
          reason: 'Expected ART noise=true for: ${entry.message}',
        );
      }
    });

    test('isSystemNoise_keepsRealAppLogs', () {
      const appLines = [
        '12-24 15:08:00.001 D/CheckoutVM(25508): Submitting order #1042',
        '12-24 15:08:00.123 E/OkHttp(25508): HTTP 500 Internal Server Error',
        '12-24 15:08:00.200 I/AuthRepo(25508): Token refreshed successfully',
        '12-24 15:08:00.300 W/MyCache(25508): Cache miss for user_profile',
      ];
      for (var i = 0; i < appLines.length; i++) {
        final entry = LogcatParser.parseLine(
          id: i,
          line: appLines[i],
          targetPid: 25508,
        );
        expect(entry, isNotNull);
        expect(
          LogcatParser.isSystemNoise(entry!),
          isFalse,
          reason: 'Expected app log kept: ${entry.tag}',
        );
      }
    });
  });
}
