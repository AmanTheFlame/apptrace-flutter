import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'leak_report.dart';
import 'leak_watcher.dart';

final leakWatcherProvider = Provider<LeakWatcher>((ref) => LeakWatcher.shared);

class LeaksState {
  final int watchingCount;
  final List<LeakReport> leaks;

  const LeaksState({this.watchingCount = 0, this.leaks = const []});
}

final leaksNotifierProvider = NotifierProvider<LeaksNotifier, LeaksState>(
  LeaksNotifier.new,
);

/// Exposes [LeakWatcher] state to the Leaks tab.
class LeaksNotifier extends Notifier<LeaksState> {
  @override
  LeaksState build() {
    final watcher = ref.watch(leakWatcherProvider);
    void sync() => state = _snapshot(watcher);
    watcher.addListener(sync);
    ref.onDispose(() => watcher.removeListener(sync));
    return _snapshot(watcher);
  }

  void checkNow() => ref.read(leakWatcherProvider).checkNow();

  void clear() => ref.read(leakWatcherProvider).clear();

  static LeaksState _snapshot(LeakWatcher watcher) => LeaksState(
    watchingCount: watcher.watchingCount,
    leaks: watcher.leaks,
  );
}
