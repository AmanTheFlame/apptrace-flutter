import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_strings.dart';

/// Collapsible card that groups all mock rules sharing one endpoint path.
class MockRuleGroupCard extends ConsumerWidget {
  final AppTracePalette palette;
  final String endpointPath;
  final List<MockRule> rules;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const MockRuleGroupCard({
    super.key,
    required this.palette,
    required this.endpointPath,
    required this.rules,
    required this.expanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final activeCount = rules.where((rule) => rule.enabled).length;
    final hasActive = activeCount > 0;
    final countLabel = hasActive
        ? s.endpointActiveCount(activeCount, rules.length)
        : s.ruleCount(rules.length);

    return CommonExpandableGroupCard(
      palette: palette,
      title: endpointPath,
      expanded: expanded,
      onToggle: onToggle,
      countLabel: countLabel,
      highlighted: hasActive,
      child: Column(children: children),
    );
  }
}
