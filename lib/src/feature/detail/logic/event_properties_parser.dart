/// Parses `Bundle[{k=v, ...}]` strings or multi-line `key=value` / `key: value`
/// metadata into ordered pairs. Returns an empty list when [raw] is not a
/// structured property payload.
List<(String, String)> parseEventProperties(String? raw) {
  final trimmed = raw?.trim() ?? '';
  if (trimmed.isEmpty) return const [];

  if (trimmed.startsWith('Bundle[{') && trimmed.endsWith('}]')) {
    final inner = trimmed
        .substring('Bundle[{'.length, trimmed.length - '}]'.length)
        .trim();
    if (inner.isEmpty) return const [];
    return [
      for (final token in inner.split(', '))
        if (_splitPair(token, '=') case final pair? when pair.$1.isNotEmpty)
          pair,
    ];
  }

  final lines = trimmed
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  if (lines.length < 2 && !(lines.firstOrNull ?? '').contains('=')) {
    return const [];
  }
  final pairs = <(String, String)>[];
  for (final line in lines) {
    if (line.startsWith('at ') || line.contains('://')) continue;
    final pair = _splitPair(line, '=') ?? _splitPair(line, ':');
    if (pair == null || pair.$1.isEmpty || pair.$1.contains(' ')) continue;
    pairs.add(pair);
  }
  return pairs.length == lines.length && pairs.isNotEmpty ? pairs : const [];
}

(String, String)? _splitPair(String token, String separator) {
  final idx = token.indexOf(separator);
  if (idx <= 0) return null;
  return (
    token.substring(0, idx).trim(),
    token.substring(idx + separator.length).trim(),
  );
}
