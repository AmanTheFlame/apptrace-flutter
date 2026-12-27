import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Equal-width uppercase tab strip with a 2px underline on the active tab.
class EventDetailTabBar extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final AppTracePalette palette;
  final ValueChanged<int> onSelected;

  const EventDetailTabBar({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.palette,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final activeColor = p.isDark ? p.primary : p.onPrimary;
    final inactiveColor = p.isDark ? p.onSurfaceVariant : p.onPrimary;

    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: InkWell(
              onTap: () => onSelected(i),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: AppTraceTokens.gutterMd,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 2,
                      color: i == selectedIndex
                          ? activeColor
                          : Colors.transparent,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i].toUpperCase(),
                  textAlign: TextAlign.center,
                  style: AppTraceTokens.labelMd(
                    i == selectedIndex ? activeColor : inactiveColor,
                  ).copyWith(letterSpacing: 0.325),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
