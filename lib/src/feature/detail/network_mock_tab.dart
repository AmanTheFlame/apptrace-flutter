import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/detail/detail_strings.dart';
import 'package:apptrace_flutter/src/feature/detail/logic/network_mock_logic.dart';
import 'package:apptrace_flutter/src/feature/mock/inline_mock_editor.dart';

/// Mock tab: lists mocks that match this endpoint and hosts the inline editor.
class NetworkMockTab extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final s = DetailStrings.of(ref.watch(appTraceSettingsProvider).language);
    final endpointRules = mocksForEndpoint(log, rules);
    final editorRule =
        draft ?? (endpointRules.isNotEmpty ? endpointRules.first : null);
    final p = palette;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (endpointRules.isEmpty && draft == null)
          CommonEmptyState(
            icon: Icons.construction,
            title: s.noMockForEndpoint,
            subtitle: s.noMockForEndpointHint,
            palette: p,
          )
        else
          CommonCard(
            palette: p,
            title: s.endpointMocks(
              endpointRules.length,
              activeMockCount(endpointRules),
            ),
            contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final rule in endpointRules)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      '${rule.method} ${rule.pathPattern} → ${rule.statusCode}',
                      style: TextStyle(color: p.onSurface, fontSize: 13),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        AppTraceInlineMockEditor(
          key: ValueKey(editorRule?.id ?? 'new-${log.id}'),
          log: log,
          existingRule: editorRule,
          endpointRules: endpointRules,
          palette: p,
        ),
      ],
    );
  }
}
