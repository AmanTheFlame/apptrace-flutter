import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// A single settings row: title (with optional badge), subtitle, and a
/// trailing control on the right.
class SettingsRow extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String? subtitle;
  final bool monospaceSubtitle;
  final Widget? badge;
  final Widget? trailing;
  final Widget? footer;

  const SettingsRow({
    super.key,
    required this.palette,
    required this.title,
    this.subtitle,
    this.monospaceSubtitle = false,
    this.badge,
    this.trailing,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final subtitleText = subtitle;
    final footerWidget = footer;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTraceTokens.gutterLg,
        vertical: AppTraceTokens.gutterSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: AppTraceTokens.titleMd(p.onSurface),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: AppTraceTokens.gutterSm),
                      badge!,
                    ],
                  ],
                ),
                if (subtitleText != null)
                  Text(
                    subtitleText,
                    style: monospaceSubtitle
                        ? AppTraceTokens.monoSm(p.onSurfaceVariant)
                        : AppTraceTokens.bodySm(p.onSurfaceVariant),
                  ),
                if (footerWidget != null) ...[
                  const SizedBox(height: AppTraceTokens.gutterXs),
                  footerWidget,
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppTraceTokens.gutterMd),
            trailing!,
          ],
        ],
      ),
    );
  }
}
