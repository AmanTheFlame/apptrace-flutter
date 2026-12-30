import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// One uppercase, centered cell of [DbModeTabBar]. The active cell gets a 2dp
/// underline in the same color as its label.
class DbModeTab extends StatelessWidget {
  final AppTracePalette palette;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const DbModeTab({
    super.key,
    required this.palette,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final activeColor = p.primary;
    final inactiveColor = p.onSurfaceVariant;
    final color = selected ? activeColor : inactiveColor;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppTraceTokens.tabBarItemHeight),
        padding: const EdgeInsets.symmetric(vertical: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              width: 2,
              color: selected ? activeColor : Colors.transparent,
            ),
          ),
        ),
        child: Text(
          label.toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTraceTokens.labelSm(color).copyWith(letterSpacing: 0.3),
        ),
      ),
    );
  }
}
