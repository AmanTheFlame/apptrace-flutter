import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';

import 'mock_strings.dart';

/// Collapsible card that groups all mock rules sharing one endpoint path.
class MockRuleGroupCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final activeCount = rules.where((rule) => rule.enabled).length;
    final hasActive = activeCount > 0;
    final countLabel = hasActive
        ? MockStrings.format(MockStrings.endpointActiveCount, [
            activeCount,
            rules.length,
          ])
        : MockStrings.format(MockStrings.ruleCount, [rules.length]);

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
