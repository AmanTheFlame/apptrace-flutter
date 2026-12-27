import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Mocks list header: active/total summary on the left and an add-rule action on the right.
class MockListToolbar extends StatelessWidget {
  final String title;
  final String addTooltip;
  final AppTracePalette palette;
  final VoidCallback onAdd;

  const MockListToolbar({
    super.key,
    required this.title,
    required this.addTooltip,
    required this.palette,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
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
            icon: Icon(Icons.add, color: p.primary, size: 20),
          ),
        ],
      ),
    );
  }
}
