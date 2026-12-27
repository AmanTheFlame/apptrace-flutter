import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:flutter/material.dart';

/// Underline tab strip for the Rule, Headers and Body editor tabs.
class MockEditorTabStrip extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final AppTracePalette palette;
  final ValueChanged<int> onSelected;

  const MockEditorTabStrip({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.palette,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onSelected(i),
                child: Container(
                  alignment: Alignment.center,
                  height: 44,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: i == selectedIndex
                            ? p.primary
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: AppTraceTokens.labelMd(
                      i == selectedIndex ? p.primary : p.onSurfaceVariant,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
