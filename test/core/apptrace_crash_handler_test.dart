import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FlutterExceptionHandler? originalFlutterHandler;
  late bool Function(Object, StackTrace)? originalPlatformHandler;

  setUp(() {
    originalFlutterHandler = FlutterError.onError;
    originalPlatformHandler = PlatformDispatcher.instance.onError;
  });

  tearDown(() {
    FlutterError.onError = originalFlutterHandler;
    PlatformDispatcher.instance.onError = originalPlatformHandler;
  });

  test('records Flutter errors and forwards them to the previous handler', () {
    final recorded = <Object>[];
    final forwarded = <FlutterErrorDetails>[];
    FlutterError.onError = forwarded.add;
    final handler = AppTraceCrashHandler(
      onCrash: (error, _) => recorded.add(error),
    )..install();

    final details = FlutterErrorDetails(exception: StateError('boom'));
    FlutterError.onError!(details);
    handler.uninstall();

    expect(recorded.single, isA<StateError>());
    expect(forwarded.single, same(details));
  });

  test('records platform errors and returns the previous result', () {
    final recorded = <Object>[];
    PlatformDispatcher.instance.onError = (_, _) => true;
    final handler = AppTraceCrashHandler(
      onCrash: (error, _) => recorded.add(error),
    )..install();

    final handled = PlatformDispatcher.instance.onError!(
      ArgumentError('async'),
      StackTrace.current,
    );
    handler.uninstall();

    expect(recorded.single, isA<ArgumentError>());
    expect(handled, isTrue);
  });

  test('a throwing recorder does not hide the original error flow', () {
    final forwarded = <FlutterErrorDetails>[];
    FlutterError.onError = forwarded.add;
    final handler = AppTraceCrashHandler(
      onCrash: (_, _) => throw StateError('recorder failed'),
    )..install();

    FlutterError.onError!(FlutterErrorDetails(exception: Exception('x')));
    handler.uninstall();

    expect(forwarded, hasLength(1));
  });

  test('install is idempotent and uninstall restores the original handlers', () {
    final original = FlutterError.onError;
    final handler = AppTraceCrashHandler(onCrash: (_, _) {})
      ..install()
      ..install();
    expect(FlutterError.onError, isNot(same(original)));

    handler.uninstall();
    expect(FlutterError.onError, same(original));
  });

  test('uninstall leaves a handler installed by someone else in place', () {
    final handler = AppTraceCrashHandler(onCrash: (_, _) {})..install();
    void other(FlutterErrorDetails details) {}
    FlutterError.onError = other;

    handler.uninstall();

    expect(FlutterError.onError, same(other));
  });

  test('AppTraceCore.init honours the crash toggle and shutdown restores handlers', () async {
    final original = FlutterError.onError;

    AppTraceCore.init(enableCrashHandler: false, enableAnrWatchdog: false);
    expect(FlutterError.onError, same(original));

    AppTraceCore.init(enableCrashHandler: true, enableAnrWatchdog: false);
    expect(FlutterError.onError, isNot(same(original)));

    await AppTraceCore.shutdown();
    expect(FlutterError.onError, same(original));
  });
}
