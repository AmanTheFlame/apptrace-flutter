import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'leak_report.dart';
import 'leaks_strings.dart';

/// Dart port of Android's `LeakWatcher`.
///
/// Tracks objects through [WeakReference]s. Once an object has been watched for
/// [checkDelay] and is still reachable, it is reported as a leak. Dart cannot
/// force a garbage collection, so an object that is already unreachable is
/// dropped silently instead of being reported as a leak.
class LeakWatcher extends ChangeNotifier {
  static final LeakWatcher shared = LeakWatcher();

  static const int maxReports = 100;

  final Duration checkDelay;
  final int Function() _nowMillis;
  final int Function() _heapUsedMb;

  final List<_WatchedObject> _watched = [];
  List<LeakReport> _leaks = const [];
  int _nextId = 1;
  Timer? _timer;

  LeakWatcher({
    this.checkDelay = const Duration(seconds: 6),
    int Function()? nowMillis,
    int Function()? heapUsedMb,
  }) : _nowMillis = nowMillis ?? _systemNowMillis,
       _heapUsedMb = heapUsedMb ?? _processRssMb;

  int get watchingCount => _watched.length;

  List<LeakReport> get leaks => _leaks;

  void watch(
    Object target, {
    required String name,
    String reason = LeaksStrings.defaultReason,
  }) {
    _watched.add(
      _WatchedObject(
        ref: WeakReference<Object>(target),
        className: name,
        reason: reason,
        watchedAtMillis: _nowMillis(),
      ),
    );
    _scheduleNextCheck();
    notifyListeners();
  }

  /// Checks all watched objects. Reachable objects older than [checkDelay] are
  /// reported; objects that are no longer reachable are dropped.
  void checkNow() {
    final now = _nowMillis();
    final usedMb = _heapUsedMb();
    final detected = <LeakReport>[];

    _watched.removeWhere((item) {
      if (item.ref.target == null) return true;
      final retained = now - item.watchedAtMillis;
      if (retained < checkDelay.inMilliseconds) return false;
      detected.add(
        LeakReport(
          id: _nextId++,
          className: item.className,
          reason: item.reason,
          retainedMillis: retained,
          detectedAtMillis: now,
          heapUsedMb: usedMb,
        ),
      );
      return true;
    });

    if (detected.isNotEmpty) {
      _leaks = [...detected, ..._leaks].take(maxReports).toList(growable: false);
    }
    _scheduleNextCheck();
    notifyListeners();
  }

  void clear() {
    _leaks = const [];
    notifyListeners();
  }

  void _scheduleNextCheck() {
    if (_watched.isEmpty) {
      _timer?.cancel();
      _timer = null;
      return;
    }
    if (_timer?.isActive ?? false) return;
    final oldest = _watched
        .map((item) => item.watchedAtMillis)
        .reduce((a, b) => a < b ? a : b);
    final waitMillis = (oldest + checkDelay.inMilliseconds) - _nowMillis();
    _timer = Timer(
      Duration(milliseconds: waitMillis < 0 ? 0 : waitMillis),
      checkNow,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }

  static int _systemNowMillis() => DateTime.now().millisecondsSinceEpoch;

  /// Dart exposes no heap-used API; resident set size is the closest proxy.
  static int _processRssMb() => ProcessInfo.currentRss ~/ (1024 * 1024);
}

class _WatchedObject {
  final WeakReference<Object> ref;
  final String className;
  final String reason;
  final int watchedAtMillis;

  const _WatchedObject({
    required this.ref,
    required this.className,
    required this.reason,
    required this.watchedAtMillis,
  });
}
