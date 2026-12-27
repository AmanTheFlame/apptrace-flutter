import 'package:flutter/foundation.dart';

/// Stability bucket derived from recomposition rate and cadence.
enum RecompositionStability {
  stable('STABLE'),
  warm('WARM'),
  unstable('UNSTABLE');

  const RecompositionStability(this.label);

  final String label;
}

class RecompositionEntry {
  const RecompositionEntry({
    required this.name,
    required this.tag,
    required this.count,
    required this.firstTimestampMillis,
    required this.lastTimestampMillis,
    required this.avgIntervalMs,
    required this.ratePerSecond,
    required this.stability,
  });

  final String name;
  final String tag;
  final int count;
  final int firstTimestampMillis;
  final int lastTimestampMillis;
  final int avgIntervalMs;
  final double ratePerSecond;
  final RecompositionStability stability;
}

class _RecompositionRecord {
  _RecompositionRecord({
    required this.name,
    required this.tag,
    required this.firstTs,
    required this.index,
  }) : lastTs = firstTs;

  final String name;
  final String tag;
  final int firstTs;
  final int index;
  int count = 1;
  int lastTs;
}

/// In-memory recomposition counter keyed by composable name.
///
/// Records are fed through `AppTraceCompose.track("ScreenName")`. Entries are
/// sorted unstable first, then by count descending, keeping insertion order
/// for ties.
abstract final class RecompositionTracker {
  static const List<String> filters = ['ALL', 'UNSTABLE', 'WARM', 'STABLE'];

  static final Map<String, _RecompositionRecord> _records = {};

  static final ValueNotifier<List<RecompositionEntry>> entries =
      ValueNotifier<List<RecompositionEntry>>(const []);

  static void record(String name, {String tag = ''}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = _records[cleanName];
    if (existing == null) {
      _records[cleanName] = _RecompositionRecord(
        name: cleanName,
        tag: tag.trim(),
        firstTs: now,
        index: _records.length,
      );
    } else {
      existing.count += 1;
      existing.lastTs = now;
    }
    _emitSnapshot();
  }

  static void clear() {
    _records.clear();
    entries.value = const [];
  }

  static void _emitSnapshot() {
    final snapshot = [for (final r in _records.values) _toEntry(r)];
    final indexByName = {for (final r in _records.values) r.name: r.index};
    snapshot.sort((a, b) {
      final aUnstable = a.stability == RecompositionStability.unstable;
      final bUnstable = b.stability == RecompositionStability.unstable;
      if (aUnstable != bUnstable) return aUnstable ? -1 : 1;
      if (a.count != b.count) return b.count.compareTo(a.count);
      return indexByName[a.name]!.compareTo(indexByName[b.name]!);
    });
    entries.value = snapshot;
  }

  static RecompositionEntry _toEntry(_RecompositionRecord r) {
    final rate = _rateOf(r);
    return RecompositionEntry(
      name: r.name,
      tag: r.tag,
      count: r.count,
      firstTimestampMillis: r.firstTs,
      lastTimestampMillis: r.lastTs,
      avgIntervalMs: _avgIntervalOf(r),
      ratePerSecond: rate,
      stability: _stabilityOf(r, rate),
    );
  }

  static int _elapsedOf(_RecompositionRecord r) {
    final elapsed = r.lastTs - r.firstTs;
    return elapsed < 1 ? 1 : elapsed;
  }

  static int _avgIntervalOf(_RecompositionRecord r) {
    if (r.count <= 1) return 0;
    final transitions = r.count - 1 < 1 ? 1 : r.count - 1;
    return _elapsedOf(r) ~/ transitions;
  }

  static double _rateOf(_RecompositionRecord r) {
    if (r.count <= 1) return 0;
    final elapsed = _elapsedOf(r);
    return (r.count - 1) * 1000.0 / (elapsed < 250 ? 250 : elapsed);
  }

  static RecompositionStability _stabilityOf(
    _RecompositionRecord r,
    double rate,
  ) {
    final avg = _avgIntervalOf(r);
    if (rate >= 5 || (r.count >= 20 && avg >= 1 && avg <= 249)) {
      return RecompositionStability.unstable;
    }
    if (rate >= 1.5 || (r.count >= 8 && avg >= 1 && avg <= 699)) {
      return RecompositionStability.warm;
    }
    return RecompositionStability.stable;
  }
}
