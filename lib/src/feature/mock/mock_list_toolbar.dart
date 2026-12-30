import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Mocks list header: active/total summary on the left and the add-rule and
/// pause-all actions on the right.
class MockListToolbar extends StatelessWidget {
  final String title;
  final String addTooltip;
  final String pauseTooltip;
  final AppTracePalette palette;
  final VoidCallback onAdd;
  final VoidCallback onPauseAll;

  const MockListToolbar({
    super.key,
    required this.title,
    required this.addTooltip,
    required this.pauseTooltip,
    required this.palette,
    required this.onAdd,
    required this.onPauseAll,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      constraints: const BoxConstraints(
        minHeight: AppTraceTokens.tabBarItemHeight + 2,
      ),
      padding: const EdgeInsets.fromLTRB(12, 0, 6, 0),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTraceTokens.labelMd(p.onSurfaceVariant),
            ),
          ),
          IconButton(
            tooltip: addTooltip,
            onPressed: onAdd,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.add, color: p.primary, size: 20),
          ),
          IconButton(
            tooltip: pauseTooltip,
            onPressed: onPauseAll,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.pause_circle_outline, color: p.primary, size: 20),
          ),
        ],
      ),
    );
  }
}
