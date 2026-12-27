import 'dart:convert';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Port of Android `CurlHelpers.parseCurlHeaders`: one `Name: value` header
/// per line. Lines without a colon or with an empty name are skipped; the
/// first colon splits name from value so values may contain colons.
Map<String, String> parseCurlHeaders(String raw) {
  final headers = <String, String>{};
  for (final line in const LineSplitter().convert(raw)) {
    final sep = line.indexOf(':');
    if (sep <= 0) continue;
    final name = line.substring(0, sep).trim();
    final value = line.substring(sep + 1).trim();
    if (name.isNotEmpty) headers[name] = value;
  }
  return headers;
}

/// Port of Android `CurlHelpers.isValidCurlUrl`: only `http://` and
/// `https://` URLs are accepted.
bool isValidCurlUrl(String raw) => raw.isHttpUrl;
