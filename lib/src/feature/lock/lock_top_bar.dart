import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Sticky header: optional back arrow plus the screen title.
class LockTopBar extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String backLabel;
  final VoidCallback? onBack;

  const LockTopBar({
    super.key,
    required this.palette,
    required this.title,
    required this.backLabel,
    this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final background = p.isDark ? p.surface : p.primary;
    final foreground = p.isDark ? p.onSurface : p.onPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTraceTokens.gutterSm,
            vertical: AppTraceTokens.gutterMd,
          ),
          child: Row(
            children: [
              if (onBack != null)
                IconButton(
                  onPressed: onBack,
                  tooltip: backLabel,
                  color: foreground,
                  iconSize: 20,
                  padding: const EdgeInsets.all(AppTraceTokens.gutterSm),
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.arrow_back),
                ),
              if (onBack != null) const SizedBox(width: AppTraceTokens.gutterSm),
              Expanded(
                child: Text(
                  title,
                  style: AppTraceTokens.titleLg(foreground),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
