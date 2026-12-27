import 'dart:ui';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/foundation.dart';

/// Records uncaught Flutter and platform errors via [onCrash], then forwards
/// them to the previously installed handlers.
///
/// Flutter equivalent of Android's `AppTraceCrashHandler`: it hooks
/// [FlutterError.onError] (framework errors) and [PlatformDispatcher.onError]
/// (uncaught async and engine errors). Flutter has no process-level default
/// handler, so errors are not re-thrown after recording.
class AppTraceCrashHandler implements CrashHandler {
  final void Function(Object error, StackTrace? stackTrace) onCrash;

  AppTraceCrashHandler({required this.onCrash});

  bool _installed = false;
  FlutterExceptionHandler? _previousFlutterHandler;
  ErrorCallback? _previousPlatformHandler;

  @override
  void install() {
    if (_installed) return;
    _installed = true;
    _previousFlutterHandler = FlutterError.onError;
    _previousPlatformHandler = PlatformDispatcher.instance.onError;
    FlutterError.onError = _handleFlutterError;
    PlatformDispatcher.instance.onError = _handlePlatformError;
  }

  @override
  void uninstall() {
    if (!_installed) return;
    _installed = false;
    if (FlutterError.onError == _handleFlutterError) {
      FlutterError.onError = _previousFlutterHandler;
    }
    if (PlatformDispatcher.instance.onError == _handlePlatformError) {
      PlatformDispatcher.instance.onError = _previousPlatformHandler;
    }
    _previousFlutterHandler = null;
    _previousPlatformHandler = null;
  }

  void _handleFlutterError(FlutterErrorDetails details) {
    _record(details.exception, details.stack);
    _previousFlutterHandler?.call(details);
  }

  bool _handlePlatformError(Object error, StackTrace stack) {
    _record(error, stack);
    // `false` leaves the error unhandled when no previous handler claims it.
    return _previousPlatformHandler?.call(error, stack) ?? false;
  }

  void _record(Object error, StackTrace? stack) {
    try {
      onCrash(error, stack);
    } catch (_) {
      // A failing crash recorder must never mask the original error.
    }
  }
}
