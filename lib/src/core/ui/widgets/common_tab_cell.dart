import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_tab_item.dart';

/// Single tab in [CommonTabBar] with a 2dp underline when selected.
class CommonTabCell extends StatelessWidget {
  final CommonTabItem item;
  final bool selected;
  final AppTracePalette palette;
  final double width;
  final VoidCallback onClick;

  const CommonTabCell({
    super.key,
    required this.item,
    required this.selected,
    required this.palette,
    required this.width,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final textColor = !item.enabled
        ? p.onSurfaceVariant.withValues(alpha: 0.38)
        : selected
        ? p.primary
        : p.onSurfaceVariant;
    final count = item.count;
    return SizedBox(
      width: width,
      child: InkWell(
        onTap: item.enabled ? onClick : null,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                  if (count != null)
                    Text(
                      ' ($count)',
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13,
                        color: textColor,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              height: 2,
              width: double.infinity,
              color: selected ? p.primary : p.surface,
            ),
          ],
        ),
      ),
    );
  }
}
