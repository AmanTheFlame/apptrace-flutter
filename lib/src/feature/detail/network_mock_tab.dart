import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/network_mock_logic.dart';
import 'package:apptrace_flutter/src/feature/mock/inline_mock_editor.dart';

/// Mock tab: hosts the inline "Mock This Endpoint" editor for this request.
class NetworkMockTab extends StatelessWidget {
  final NetworkLog log;
  final List<MockRule> rules;
  final MockRule? draft;
  final AppTracePalette palette;

  const NetworkMockTab({
    super.key,
    required this.log,
    required this.rules,
    required this.palette,
    this.draft,
  });

  @override
  Widget build(BuildContext context) {
    final endpointRules = mocksForEndpoint(log, rules);
    final editorRule =
        draft ?? (endpointRules.isNotEmpty ? endpointRules.first : null);

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        AppTraceInlineMockEditor(
          key: ValueKey(editorRule?.id ?? 'new-${log.id}'),
          log: log,
          existingRule: editorRule,
          endpointRules: endpointRules,
          palette: palette,
        ),
      ],
    );
  }
}
