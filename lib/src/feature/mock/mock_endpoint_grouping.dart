import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Normalizes a path pattern for endpoint grouping and conflict detection:
/// trims whitespace, drops trailing slashes, and lowercases.
String normalizeEndpointKey(String pathPattern) =>
    pathPattern.trim().replaceAll(RegExp(r'/+$'), '').toLowerCase();

/// Groups [rules] by their normalized endpoint, preserving first-seen order.
Map<String, List<MockRule>> groupRulesByEndpoint(List<MockRule> rules) {
  final groups = <String, List<MockRule>>{};
  for (final rule in rules) {
    groups.putIfAbsent(normalizeEndpointKey(rule.pathPattern), () => []).add(rule);
  }
  return groups;
}

/// Number of enabled rules in [rules].
int activeMockCount(List<MockRule> rules) =>
    rules.where((rule) => rule.enabled).length;
