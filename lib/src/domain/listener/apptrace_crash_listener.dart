import 'package:apptrace_flutter/src/domain/model/trace_event.dart';

/// Callback signature for receiving crash events recorded by AppTrace.
///
/// Implement this listener to forward live crash details and formatted stack traces
/// to external error monitoring backends or custom analytics APIs.
typedef AppTraceCrashListener = void Function(
  Object error,
  StackTrace? stackTrace,
  TraceEvent event,
);
