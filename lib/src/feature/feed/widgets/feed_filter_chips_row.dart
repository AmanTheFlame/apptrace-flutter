import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Feed type selector rendered as a tab bar (All/HTTP/Crash/ANR/Event).
class FeedFilterChipsRow extends StatelessWidget {
  final AppTracePalette palette;
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const FeedFilterChipsRow({
    super.key,
    required this.palette,
    required this.labels,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final selected = selectedIndex.clamp(0, labels.length - 1);
    return ColoredBox(
      color: p.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onSelect(i),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          height: AppTraceTokens.tabBarItemHeight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Center(
                              child: Text(
                                labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: i == selected
                                      ? p.primary
                                      : p.onSurfaceVariant,
                                  fontWeight: i == selected
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Container(
                          height: 2,
                          width: double.infinity,
                          color: i == selected ? p.primary : p.surface,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: p.outlineVariant.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
