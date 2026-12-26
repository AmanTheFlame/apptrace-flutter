/// Parsed HTTP request produced by [CurlParser.parse].
class ParsedCurlRequest {
  final String method;
  final String url;
  final Map<String, String> headers;
  final String? body;

  const ParsedCurlRequest({
    required this.method,
    required this.url,
    this.headers = const {},
    this.body,
  });
}

/// Pure, dependency-free parser for common `curl` commands (supports
/// `-X/--request`, `-H/--header`, `-d/--data/--data-raw/--data-binary`,
/// single/double quotes, and backslash line continuations).
class CurlParser {
  CurlParser._();

  static ParsedCurlRequest? parse(String raw) {
    final cleaned = raw
        .replaceAll('\\\r\n', ' ')
        .replaceAll('\\\n', ' ')
        .trim();
    if (cleaned.isEmpty) return null;

    final tokens = _tokenize(cleaned);
    if (tokens.isEmpty) return null;

    final startIndex = tokens.first.toLowerCase() == 'curl' ? 1 : 0;
    String? method;
    String? url;
    final headers = <String, String>{};
    String? body;

    var i = startIndex;
    while (i < tokens.length) {
      final token = tokens[i];
      if ((token == '-X' || token == '--request') && i + 1 < tokens.length) {
        method = tokens[i + 1].toUpperCase();
        i += 2;
        continue;
      }
      if ((token == '-H' || token == '--header') && i + 1 < tokens.length) {
        final next = tokens[i + 1];
        final sep = next.indexOf(':');
        if (sep > 0) {
          final k = next.substring(0, sep).trim();
          final v = next.substring(sep + 1).trim();
          if (k.isNotEmpty) headers[k] = v;
        }
        i += 2;
        continue;
      }
      if ((token == '-d' ||
              token == '--data' ||
              token == '--data-raw' ||
              token == '--data-binary') &&
          i + 1 < tokens.length) {
        body = tokens[i + 1];
        i += 2;
        continue;
      }
      if (token == '--url' && i + 1 < tokens.length) {
        url = tokens[i + 1];
        i += 2;
        continue;
      }
      if (url == null) {
        final lower = token.toLowerCase();
        if (lower.startsWith('http://') || lower.startsWith('https://')) {
          url = token;
        }
      }
      i++;
    }

    final resolvedUrl = url?.trim();
    if (resolvedUrl == null || resolvedUrl.isEmpty) return null;
    final resolvedMethod = method ?? (body != null ? 'POST' : 'GET');

    return ParsedCurlRequest(
      method: resolvedMethod,
      url: resolvedUrl,
      headers: headers,
      body: body,
    );
  }

  static List<String> _tokenize(String input) {
    final out = <String>[];
    final current = StringBuffer();
    var inSingle = false;
    var inDouble = false;
    var escape = false;
    var hasToken = false;

    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      if (escape) {
        current.write(ch);
        escape = false;
        hasToken = true;
      } else if (ch == '\\' && !inSingle) {
        escape = true;
      } else if (ch == "'" && !inDouble) {
        inSingle = !inSingle;
        hasToken = true;
      } else if (ch == '"' && !inSingle) {
        inDouble = !inDouble;
        hasToken = true;
      } else if (ch.trim().isEmpty && !inSingle && !inDouble) {
        if (hasToken) {
          out.add(current.toString());
          current.clear();
          hasToken = false;
        }
      } else {
        current.write(ch);
        hasToken = true;
      }
    }
    if (hasToken) out.add(current.toString());
    return out;
  }
}
