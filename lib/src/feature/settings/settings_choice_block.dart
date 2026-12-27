import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Stacked block for a multi-option choice: a header row (title, subtitle,
/// optional mono value on the right) followed by the option [child].
class SettingsChoiceBlock extends StatelessWidget {
  final AppTracePalette palette;
  final String? title;
  final String? subtitle;
  final String? valueLabel;
  final Widget child;

  const SettingsChoiceBlock({
    super.key,
    required this.palette,
    required this.child,
    this.title,
    this.subtitle,
    this.valueLabel,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final titleText = title;
    final subtitleText = subtitle;
    final value = valueLabel;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTraceTokens.gutterLg,
        vertical: AppTraceTokens.gutterSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (titleText != null || subtitleText != null || value != null)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (titleText != null)
                        Text(
                          titleText,
                          style: AppTraceTokens.titleMd(p.onSurface),
                        ),
                      if (subtitleText != null)
                        Text(
                          subtitleText,
                          style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: AppTraceTokens.gutterMd),
                  Text(value, style: AppTraceTokens.monoMd(p.primary)),
                ],
              ],
            ),
          const SizedBox(height: AppTraceTokens.gutterSm),
          child,
        ],
      ),
    );
  }
}
