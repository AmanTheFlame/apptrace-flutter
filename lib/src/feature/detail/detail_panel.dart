import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Bordered surface panel used by the redesigned detail tabs.
class DetailPanel extends StatelessWidget {
  final AppTracePalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const DetailPanel({
    super.key,
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(AppTraceTokens.gutterMd),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(
          color: palette.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: child,
    );
  }
}
