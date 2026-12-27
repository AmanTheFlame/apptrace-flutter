import 'dart:async';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/foundation.dart';

/// Detects UI-isolate stalls longer than the configured threshold and reports
/// them via [onAnr] with the blocked duration in milliseconds.
///
/// Flutter equivalent of Android's `AppTraceAnrWatchdog`. Android samples the
/// main thread from a background thread; Dart cannot read another isolate's
/// stack, so the watchdog runs in its own isolate instead:
///
/// * The watchdog isolate posts a ping to the UI isolate, then sleeps for the
///   threshold.
/// * The UI isolate answers every ping with the current threshold. A missing
///   answer means its event loop was blocked for the whole interval.
/// * Each stall is reported once, like Android's `lastReportedTick` logic.
///
/// Known differences from Android:
/// * The main-thread stack trace is not available, so ANR events carry no stack.
/// * The report is delivered through the UI isolate's event queue, so it is
///   logged once the stalled isolate resumes, with the threshold as the
///   blocked duration (a lower bound of the real stall).
/// * Not supported on Web, where it is a no-op.
class AppTraceAnrWatchdog implements AnrWatchdog {
  /// Minimum threshold accepted by the watchdog loop, matching Android.
  static const int minThresholdMs = 1000;

  /// Clamps a configured threshold to the watchdog's supported minimum.
  static int clampThresholdMs(int thresholdMs) =>
      math.max(thresholdMs, minThresholdMs);

  /// Returns the ANR threshold in ms for a setting in minutes, with a minimum
  /// of one minute, matching Android's `max(anrThresholdMinutes, 1) * 60000`.
  static int thresholdMsFromMinutes(int minutes) =>
      math.max(minutes, 1) * 60000;

  final int Function() thresholdMsProvider;
  final void Function(int blockedMs) onAnr;

  AppTraceAnrWatchdog({required this.thresholdMsProvider, required this.onAnr});

  static const String _pingMessage = 'ping';
  static const String _anrMessage = 'anr';

  ReceivePort? _port;
  SendPort? _watchdogPort;
  Isolate? _isolate;

  /// Whether the watchdog isolate is currently running.
  bool get isRunning => _port != null;

  @override
  Future<void> start() async {
    if (kIsWeb || _port != null) return;
    final port = ReceivePort();
    _port = port;
    port.listen(_onMessage);
    try {
      final isolate = await Isolate.spawn<List<Object>>(_watchdogMain, [
        port.sendPort,
        clampThresholdMs(thresholdMsProvider()),
      ], debugName: 'AppTrace-ANR-Watchdog');
      if (identical(_port, port)) {
        _isolate = isolate;
      } else {
        isolate.kill(priority: Isolate.immediate);
      }
    } catch (_) {
      // Isolates can be unavailable in some embedders; the watchdog is optional.
      await stop();
    }
  }

  @override
  Future<void> stop() async {
    _isolate?.kill(priority: Isolate.immediate);
    _isolate = null;
    _watchdogPort = null;
    _port?.close();
    _port = null;
  }

  void _onMessage(Object? message) {
    if (message is SendPort) {
      _watchdogPort = message;
      return;
    }
    if (message == _pingMessage) {
      _watchdogPort?.send(clampThresholdMs(thresholdMsProvider()));
      return;
    }
    if (message is List && message.length == 2 && message[0] == _anrMessage) {
      final blockedMs = message[1];
      if (blockedMs is int) onAnr(blockedMs);
    }
  }

  static Future<void> _watchdogMain(List<Object> args) async {
    final mainPort = args[0] as SendPort;
    var thresholdMs = args[1] as int;
    final inbox = ReceivePort();
    mainPort.send(inbox.sendPort);

    var acks = 0;
    var lastReportedTick = -1;
    inbox.listen((message) {
      if (message is int) {
        acks += 1;
        thresholdMs = message;
      }
    });

    while (true) {
      final before = acks;
      mainPort.send(_pingMessage);
      await Future<void>.delayed(Duration(milliseconds: thresholdMs));
      if (acks == before && lastReportedTick != before) {
        lastReportedTick = before;
        mainPort.send([_anrMessage, thresholdMs]);
      }
    }
  }
}
