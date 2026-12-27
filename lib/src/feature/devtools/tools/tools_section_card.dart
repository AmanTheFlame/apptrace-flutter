import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

/// Bordered section container with an uppercase title, matching Android's `ToolsSectionCard`.
class ToolsSectionCard extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final Widget child;

  const ToolsSectionCard({
    super.key,
    required this.title,
    required this.palette,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: palette.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
