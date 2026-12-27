import 'dart:convert';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// HTTP methods offered by the mock editor, matching Android's `MOCK_HTTP_METHODS`.
const List<String> mockHttpMethods = [
  'GET',
  'POST',
  'PUT',
  'PATCH',
  'DELETE',
  'ANY',
];

/// Body format pills, matching Android's mock payload format selector.
enum MockBodyFormat {
  json('JSON'),
  text('Text'),
  xml('XML'),
  html('HTML'),
  empty('Empty');

  final String label;
  const MockBodyFormat(this.label);
}

/// One editable response header row. [id] keeps widget keys stable across edits.
class MockHeaderDraft {
  final int id;
  final String key;
  final String value;

  const MockHeaderDraft({required this.id, required this.key, required this.value});

  MockHeaderDraft copyWith({String? key, String? value}) =>
      MockHeaderDraft(id: id, key: key ?? this.key, value: value ?? this.value);
}

/// Immutable form state for the mock rule editor, mirroring Android's
/// `MockRuleFormState`. Numeric fields stay as text so partial input is preserved.
class MockRuleDraft {
  static const String defaultBody = '{\n  "mocked": true\n}';
  static const int emptyFormatStatus = 204;

  final String? existingId;
  final bool enabled;
  final String method;
  final String pathPattern;
  final String status;
  final String delay;
  final MockBodyFormat format;
  final String body;
  final String lastNonEmptyBody;
  final String lastNonEmptyStatus;
  final List<MockHeaderDraft> headers;

  const MockRuleDraft({
    this.existingId,
    this.enabled = false,
    this.method = 'GET',
    this.pathPattern = '',
    this.status = '200',
    this.delay = '0',
    this.format = MockBodyFormat.json,
    this.body = defaultBody,
    this.lastNonEmptyBody = defaultBody,
    this.lastNonEmptyStatus = '200',
    this.headers = const [],
  });

  /// Creates a draft for a new mock (blank path, disabled) or prefills from [rule].
  factory MockRuleDraft.from(MockRule? rule) {
    if (rule == null) return const MockRuleDraft();
    final body = rule.responseBody;
    final status = '${rule.statusCode}';
    return MockRuleDraft(
      existingId: rule.id,
      enabled: rule.enabled,
      method: rule.method.toUpperCase(),
      pathPattern: rule.pathPattern,
      status: status,
      delay: '${rule.delayMs}',
      format: _detectFormat(body),
      body: body,
      lastNonEmptyBody: body,
      lastNonEmptyStatus: status,
      headers: [
        for (final (index, entry) in rule.responseHeaders.entries.indexed)
          MockHeaderDraft(id: index, key: entry.key, value: entry.value),
      ],
    );
  }

  int? get _statusValue => int.tryParse(status.trim());

  /// Save and Update stay disabled unless the path, status and delay are valid.
  bool get isValid {
    final statusOk = _statusValue != null && _statusValue! >= 100 && _statusValue! <= 599;
    final trimmedDelay = delay.trim();
    final delayOk =
        trimmedDelay.isEmpty || (int.tryParse(trimmedDelay) ?? -1) >= 0;
    return pathPattern.trim().isNotEmpty && statusOk && delayOk;
  }

  MockRuleDraft copyWith({
    bool? enabled,
    String? method,
    String? pathPattern,
    String? status,
    String? delay,
    String? body,
    List<MockHeaderDraft>? headers,
  }) {
    return MockRuleDraft(
      existingId: existingId,
      enabled: enabled ?? this.enabled,
      method: method ?? this.method,
      pathPattern: pathPattern ?? this.pathPattern,
      status: status ?? this.status,
      delay: delay ?? this.delay,
      format: format,
      body: body ?? this.body,
      lastNonEmptyBody: lastNonEmptyBody,
      lastNonEmptyStatus: lastNonEmptyStatus,
      headers: headers ?? this.headers,
    );
  }

  /// Switches the body format. Choosing Empty clears the body and sets 204 while
  /// remembering the previous body and status; leaving Empty restores them.
  MockRuleDraft withFormat(MockBodyFormat next) {
    if (next == format) return this;
    if (next == MockBodyFormat.empty) {
      return MockRuleDraft(
        existingId: existingId,
        enabled: enabled,
        method: method,
        pathPattern: pathPattern,
        status: '$emptyFormatStatus',
        delay: delay,
        format: next,
        body: '',
        lastNonEmptyBody: body,
        lastNonEmptyStatus: status,
        headers: headers,
      );
    }
    final leavingEmpty = format == MockBodyFormat.empty;
    return MockRuleDraft(
      existingId: existingId,
      enabled: enabled,
      method: method,
      pathPattern: pathPattern,
      status: leavingEmpty ? lastNonEmptyStatus : status,
      delay: delay,
      format: next,
      body: leavingEmpty ? lastNonEmptyBody : body,
      lastNonEmptyBody: lastNonEmptyBody,
      lastNonEmptyStatus: lastNonEmptyStatus,
      headers: headers,
    );
  }

  /// Builds the persisted [MockRule]. Mirrors Android's `MockRuleFormState.toRule`.
  MockRule toRule() {
    final normalizedHeaders = <String, String>{};
    for (final header in headers) {
      final key = header.key.trim().toLowerCase();
      if (key.isEmpty) continue;
      normalizedHeaders[key] = header.value.trim();
    }
    if (normalizedHeaders.isEmpty) {
      normalizedHeaders['content-type'] = 'application/json';
    }
    final trimmedDelay = delay.trim();
    final parsedDelay = int.tryParse(trimmedDelay) ?? 0;
    return MockRule(
      id: existingId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      enabled: enabled,
      method: method.trim().toUpperCase().isEmpty
          ? 'GET'
          : method.trim().toUpperCase(),
      pathPattern: pathPattern.trim().isEmpty ? '/' : pathPattern.trim(),
      statusCode: _statusValue ?? 200,
      delayMs: parsedDelay < 0 ? 0 : parsedDelay,
      responseBody: normalizePayloadForMock(body),
      responseHeaders: normalizedHeaders,
    );
  }

  static MockBodyFormat _detectFormat(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return MockBodyFormat.empty;
    try {
      jsonDecode(trimmed);
      return MockBodyFormat.json;
    } on FormatException {
      return MockBodyFormat.text;
    }
  }
}

/// Pretty-prints JSON bodies with two-space indentation like Android's
/// `normalizePayloadForMock`. Malformed JSON objects are wrapped in an error envelope.
String normalizePayloadForMock(String raw) {
  final candidate = raw.trim();
  if (candidate.isEmpty) return '{}';
  const encoder = JsonEncoder.withIndent('  ');
  try {
    final decoded = jsonDecode(candidate);
    if (decoded is Map || decoded is List) return encoder.convert(decoded);
    return candidate;
  } on FormatException {
    if (candidate.startsWith('{') || candidate.startsWith('[')) {
      return encoder.convert({
        'success': false,
        'message': 'Invalid JSON input was auto-wrapped',
        'raw': candidate,
      });
    }
    return candidate;
  }
}
