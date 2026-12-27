/// One captured Logcat line. Mirrors Android `LogcatEntry`.
class LogcatEntry {
  final int id;
  final String timestamp;
  final String level;
  final String tag;
  final String message;
  final String raw;
  final int? pid;

  const LogcatEntry({
    required this.id,
    required this.timestamp,
    required this.level,
    required this.tag,
    required this.message,
    required this.raw,
    this.pid,
  });
}
