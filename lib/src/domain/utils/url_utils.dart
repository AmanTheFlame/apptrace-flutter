/// URL and query-string helpers. Ports `UrlUtils.kt`.
abstract final class UrlUtils {
  /// Host name of [url], or an empty string when it cannot be parsed.
  static String extractHost(String url) => _parse(url)?.host ?? '';

  /// Raw path plus raw query (`/path?query`). Falls back to [url] when unparsable.
  static String extractPathWithQuery(String url) {
    if (_parse(url) == null) return url;
    final path = _rawPath(url);
    final query = _rawQuery(url);
    return query.isEmpty ? path : '$path?$query';
  }

  /// Raw `key=value` pairs from the query string, in order.
  static List<(String, String)> parseQueryParams(String url) {
    final raw = _parse(url) == null ? null : _rawQuery(url);
    if (raw == null || raw.trim().isEmpty) return const [];
    final pairs = <(String, String)>[];
    for (final pair in raw.split('&')) {
      if (pair.trim().isEmpty) continue;
      final idx = pair.indexOf('=');
      pairs.add(
        idx < 0 ? (pair, '') : (pair.substring(0, idx), pair.substring(idx + 1)),
      );
    }
    return pairs;
  }

  /// Removes any query string and surrounding whitespace from [path].
  static String stripQuery(String path) => path.split('?').first.trim();

  static Uri? _parse(String url) {
    try {
      return Uri.parse(url);
    } on FormatException {
      return null;
    }
  }

  /// Raw (still percent-encoded) path, taken from [url] so encoding is kept.
  static String _rawPath(String url) {
    final afterScheme = url.indexOf('://');
    final start = url.indexOf('/', afterScheme < 0 ? 0 : afterScheme + 3);
    if (start < 0) return '/';
    final end = _firstIndexOfAny(url, start, const ['?', '#']);
    return url.substring(start, end);
  }

  static String _rawQuery(String url) {
    final q = url.indexOf('?');
    if (q < 0) return '';
    final hash = url.indexOf('#', q);
    return hash < 0 ? url.substring(q + 1) : url.substring(q + 1, hash);
  }

  static int _firstIndexOfAny(String text, int from, List<String> needles) {
    var result = text.length;
    for (final needle in needles) {
      final idx = text.indexOf(needle, from);
      if (idx >= 0 && idx < result) result = idx;
    }
    return result;
  }
}
