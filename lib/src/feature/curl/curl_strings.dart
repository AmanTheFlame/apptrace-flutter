/// Literal strings from Android `CurlScreen.kt`, kept word for word.
abstract final class CurlStrings {
  static const String inputLabel = 'Paste cURL command';

  static const String inputPlaceholder =
      'curl -X POST https://api.example.com/items -H "Content-Type: application/json" -d \'{"a":1}\'';

  static const String invalidCommand =
      'Could not find a valid http/https URL in cURL';

  static const String sendCurl = 'Send cURL';

  static const String sending = 'Sending...';

  static String parsedSummary({
    required String method,
    required String url,
    required int headerCount,
  }) => '$method $url • $headerCount header(s)';
}
