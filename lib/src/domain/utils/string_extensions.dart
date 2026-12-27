/// String helpers shared across domain, network, and persistence code.
///
/// Ports `core/common/extensions/StringExtensions.kt`.
library;

const String _httpPrefix = 'http://';
const String _httpsPrefix = 'https://';

extension AppTraceStringX on String {
  /// Truncates to [maxLength] characters and appends a truncation notice.
  String truncateWithNotice(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}\n… [truncated ${length - maxLength} chars]';
  }

  /// Escapes single quotes for inclusion inside single-quoted shell strings.
  String escapeSingleQuotes() => replaceAll("'", "'\\''");

  /// Lowercase, filesystem-safe slug. Returns [fallback] when nothing remains.
  String safeFileSlug({int maxLength = 40, String fallback = 'trace'}) {
    final slug = toLowerCase()
        .replaceAll(RegExp('[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final truncated = slug.length > maxLength
        ? slug.substring(0, maxLength)
        : slug;
    return truncated.isEmpty ? fallback : truncated;
  }

  /// Case-insensitive substring check.
  bool containsIgnoreCase(String other) =>
      toLowerCase().contains(other.toLowerCase());

  /// True if any of [needles] is contained, case-insensitively.
  bool containsAnyIgnoreCase(Iterable<String> needles) =>
      needles.any(containsIgnoreCase);

  /// Case-insensitive equality.
  bool equalsIgnoreCase(String? other) =>
      other != null && toLowerCase() == other.toLowerCase();

  /// Case-insensitive prefix check.
  bool startsWithIgnoreCase(String prefix) =>
      toLowerCase().startsWith(prefix.toLowerCase());

  /// Trimmed text is an `http://` or `https://` URL.
  bool get isHttpUrl {
    final trimmed = trim();
    return trimmed.startsWithIgnoreCase(_httpPrefix) ||
        trimmed.startsWithIgnoreCase(_httpsPrefix);
  }

  /// Trimmed text starts with `{` or `[`.
  bool get isJsonCandidate {
    final trimmed = trim();
    return trimmed.startsWith('{') || trimmed.startsWith('[');
  }

  /// Text starts like an HTML document.
  bool get isHtmlCandidate {
    final trimmed = trimLeft();
    return trimmed.startsWithIgnoreCase('<!DOCTYPE html') ||
        trimmed.startsWithIgnoreCase('<html');
  }

  /// Trimmed, lowercased key used for grouping and lookup.
  String get normalizeKey => trim().toLowerCase();

  /// Counts non-overlapping, case-insensitive literal occurrences of [query].
  int countMatchesIgnoreCase(String query) {
    if (query.trim().isEmpty || isEmpty) return 0;
    final haystack = toLowerCase();
    final needle = query.toLowerCase();
    var count = 0;
    var index = haystack.indexOf(needle);
    while (index >= 0) {
      count++;
      index = haystack.indexOf(needle, index + needle.length);
    }
    return count;
  }
}
