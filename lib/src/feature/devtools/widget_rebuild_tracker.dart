import 'package:flutter/widgets.dart';

/// Tracks rebuild frequency and last build timestamp for a single Flutter widget.
class WidgetRebuildEntry {
  final String name;
  final String tag;
  final int count;
  final DateTime lastBuildTime;

  const WidgetRebuildEntry({
    required this.name,
    this.tag = '',
    required this.count,
    required this.lastBuildTime,
  });

  WidgetRebuildEntry copyWith({int? count, DateTime? lastBuildTime}) {
    return WidgetRebuildEntry(
      name: name,
      tag: tag,
      count: count ?? this.count,
      lastBuildTime: lastBuildTime ?? this.lastBuildTime,
    );
  }
}

/// Flutter's equivalent of Android's `RecompositionTracker`.
///
/// Tracks `build()` counts per widget name/tag so developers can spot excessive
/// rebuilds right inside Device Studio -> **Rebuilds**.
class WidgetRebuildTracker {
  WidgetRebuildTracker._();

  static const int _maxEntries = 120;
  static final Map<String, WidgetRebuildEntry> _byKey = {};
  static final ValueNotifier<List<WidgetRebuildEntry>> notifier =
      ValueNotifier<List<WidgetRebuildEntry>>(const []);

  static List<WidgetRebuildEntry> get entries => notifier.value;

  static void record(String name, {String tag = ''}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return;
    final key = tag.isEmpty ? cleanName : '$tag::$cleanName';
    final now = DateTime.now();
    final existing = _byKey[key];
    _byKey[key] = existing == null
        ? WidgetRebuildEntry(
            name: cleanName,
            tag: tag,
            count: 1,
            lastBuildTime: now,
          )
        : existing.copyWith(count: existing.count + 1, lastBuildTime: now);

    if (_byKey.length > _maxEntries) {
      final oldestKey = _byKey.keys.first;
      _byKey.remove(oldestKey);
    }

    final sorted = _byKey.values.toList()
      ..sort((a, b) => b.count.compareTo(a.count));
    notifier.value = List<WidgetRebuildEntry>.unmodifiable(sorted);
  }

  static void clear() {
    _byKey.clear();
    notifier.value = const [];
  }
}

/// Drop-in wrapper widget that records every `build()` of [child] into
/// [WidgetRebuildTracker] (Flutter counterpart to Compose recomposition tracking).
class AppTraceRebuildMonitor extends StatelessWidget {
  final String name;
  final String tag;
  final Widget child;

  const AppTraceRebuildMonitor({
    super.key,
    required this.name,
    this.tag = '',
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    WidgetRebuildTracker.record(name, tag: tag);
    return child;
  }
}
