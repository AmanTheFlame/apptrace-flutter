/// A watched object that was still reachable after the check delay.
class LeakReport {
  final int id;
  final String className;
  final String reason;
  final int retainedMillis;
  final int detectedAtMillis;
  final int heapUsedMb;

  const LeakReport({
    required this.id,
    required this.className,
    required this.reason,
    required this.retainedMillis,
    required this.detectedAtMillis,
    required this.heapUsedMb,
  });

  String get simpleName => className.split('.').last;

  /// Plain-text summary used by the Copy action.
  String toSummary() {
    final buffer = StringBuffer()
      ..writeln('Memory Leak Detected')
      ..writeln('Class: $className')
      ..writeln('Reason: $reason')
      ..writeln('Retained: $retainedMillis ms')
      ..writeln('Heap: $heapUsedMb MB');
    return buffer.toString();
  }
}
