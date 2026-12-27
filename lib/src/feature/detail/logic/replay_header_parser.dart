import 'dart:convert';

const int kMaxInlineReplayBodyChars = 32768;

/// Parses one `Name: value` header per line, dropping lines without a name.
Map<String, String> parseHeaderLines(String raw) {
  final out = <String, String>{};
  for (final line in const LineSplitter().convert(raw)) {
    final sep = line.indexOf(':');
    if (sep <= 0) continue;
    final name = line.substring(0, sep).trim();
    if (name.isEmpty) continue;
    out[name] = line.substring(sep + 1).trim();
  }
  return out;
}

/// Bodies above the inline limit are sent from the original payload instead of
/// the editor text.
bool isLargeReplayBody(String? body) =>
    (body?.length ?? 0) > kMaxInlineReplayBodyChars;
