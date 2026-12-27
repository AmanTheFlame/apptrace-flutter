/// Contract for detecting main-thread (UI isolate) stalls.
abstract interface class AnrWatchdog {
  Future<void> start();
  Future<void> stop();
}
