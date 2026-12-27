import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Label-and-value row with a 116px label column and a bottom divider, as in the mock editor.
class MockRuleDetailRow extends StatelessWidget {
  final String label;
  final String? hint;
  final AppTracePalette palette;
  final Widget child;

  const MockRuleDetailRow({
    super.key,
    required this.label,
    required this.palette,
    required this.child,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 116,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTraceTokens.labelMd(p.onSurfaceVariant)),
                if (hint != null)
                  Text(
                    hint!,
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}
