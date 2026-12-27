import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';

/// Ensures [target] can become active. If other enabled rules share its endpoint,
/// asks the user via the conflict sheet and disables them on confirm.
/// Returns `false` when the user cancels.
Future<bool> confirmMockActivation(
  BuildContext context, {
  required MockRule target,
  required List<MockRule> allRules,
  required AppTracePalette palette,
  required void Function(MockRule rule) disableRule,
}) async {
  final conflicts = MockRule.findConflictingActive(target, allRules);
  if (conflicts.isEmpty) return true;
  final confirmed = await showMockConflictBottomSheet(
    context,
    targetRule: target,
    conflictingRules: conflicts,
    palette: palette,
  );
  if (confirmed != true) return false;
  for (final conflict in conflicts) {
    disableRule(conflict.copyWith(enabled: false));
  }
  return true;
}
