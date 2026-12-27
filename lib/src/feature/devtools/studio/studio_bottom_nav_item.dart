import 'package:flutter/material.dart';

import '../../../core/ui/theme/apptrace_theme.dart';

/// Bottom bar cell for Device Studio: icon above a single-line label.
class StudioBottomNavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final AppTracePalette palette;
  final VoidCallback onTap;

  const StudioBottomNavItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = selected ? palette.primary : palette.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg, semanticLabel: label),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
