const _systemFramePrefixes = [
  'at android.',
  'at androidx.',
  'at java.',
  'at javax.',
  'at dalvik.',
  'at kotlin.',
  'at kotlinx.',
  'at com.android.',
  'at sun.',
];

/// True for `at ...` frames that do not belong to the Android/JVM platform.
bool isAppStackFrame(String line) {
  final trimmed = line.trim();
  return trimmed.startsWith('at ') &&
      !_systemFramePrefixes.any(trimmed.startsWith);
}

/// First [limit] application frames of [stackTrace], trimmed.
List<String> topAppStackFrames(String? stackTrace, {int limit = 2}) => [
  for (final line in (stackTrace ?? '').split('\n'))
    if (isAppStackFrame(line)) line.trim(),
].take(limit).toList();
