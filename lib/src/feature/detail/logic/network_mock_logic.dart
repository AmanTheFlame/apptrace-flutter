import 'dart:convert';

import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

String endpointPathFor(NetworkLog log) => log.path.split('?').first;

/// Rules whose trimmed, non-empty path pattern appears in the endpoint path or
/// the full URL (case-insensitive).
List<MockRule> mocksForEndpoint(NetworkLog log, List<MockRule> rules) {
  final path = endpointPathFor(log).toLowerCase();
  final url = log.url.toLowerCase();
  return rules
      .where((rule) {
        final pattern = rule.pathPattern.trim().toLowerCase();
        return pattern.isNotEmpty &&
            (path.contains(pattern) || url.contains(pattern));
      })
      .toList(growable: false);
}

int activeMockCount(List<MockRule> rules) =>
    rules.where((rule) => rule.enabled).length;

/// Builds an unsaved mock rule that replays [log]'s response for its endpoint.
MockRule buildMockDraftFromResponse(NetworkLog log) {
  final headers = <String, String>{
    for (final entry in log.responseHeaders.entries)
      entry.key.toLowerCase(): entry.value,
  };
  if (headers.isEmpty) headers['content-type'] = 'application/json';
  final body = log.responseBody;
  return MockRule(
    id: 'draft-${DateTime.now().microsecondsSinceEpoch}',
    method: log.method,
    pathPattern: endpointPathFor(log),
    statusCode: log.statusCode ?? 200,
    responseBody: body == null
        ? ''
        : body is String
        ? body
        : jsonEncode(body),
    responseHeaders: headers,
  );
}
