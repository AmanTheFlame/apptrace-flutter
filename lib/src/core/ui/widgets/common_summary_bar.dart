import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonSummaryBar`: a surfaceContainerLow strip
/// with a title, optional subtitle, and trailing actions.
class CommonSummaryBar extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final String? subtitle;
  final Color? titleColor;
  final bool useMonospaceTitle;
  final double verticalPadding;
  final List<Widget> trailing;

  const CommonSummaryBar({
    super.key,
    required this.title,
    required this.palette,
    this.subtitle,
    this.titleColor,
    this.useMonospaceTitle = false,
    this.verticalPadding = 8,
    this.trailing = const [],
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final sub = subtitle;
    return ColoredBox(
      color: p.surfaceContainerLow,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: verticalPadding,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: useMonospaceTitle ? 'monospace' : null,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: titleColor ?? p.onSurfaceVariant,
                    ),
                  ),
                  if (sub != null && sub.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      sub,
                      style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
            Row(mainAxisSize: MainAxisSize.min, children: trailing),
          ],
        ),
      ),
    );
  }
}
