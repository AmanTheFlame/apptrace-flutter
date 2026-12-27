import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Single reusable badge powering count, status, method, icon, and tag badges.
/// Mirrors Android `CommonBadge`: a 1dp bordered monospace label with 4dp
/// radius, 6h/2v padding, and 11sp bold text by default.
class CommonBadge extends StatelessWidget {
  final Color contentColor;
  final Color containerColor;
  final Color borderColor;
  final String? text;
  final IconData? icon;
  final double iconSize;
  final double radius;
  final double minSize;

  const CommonBadge({
    super.key,
    required this.contentColor,
    required this.containerColor,
    required this.borderColor,
    this.text,
    this.icon,
    this.iconSize = 12,
    this.radius = 4,
    this.minSize = 0,
  });

  @override
  Widget build(BuildContext context) {
    final label = text;
    return Container(
      constraints: BoxConstraints(minWidth: minSize, minHeight: minSize),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: contentColor),
            if (label != null && label.isNotEmpty) const SizedBox(width: 4),
          ],
          if (label != null && label.isNotEmpty)
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTraceTokens.monoSm(contentColor).copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
