import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// A settings group: uppercase primary label followed by its rows, with a
/// divider above it unless it is the first group on the tab.
class SettingsSection extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final List<Widget> children;
  final bool showTopDivider;

  const SettingsSection({
    super.key,
    required this.palette,
    required this.title,
    required this.children,
    this.showTopDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTopDivider)
          Divider(
            height: 1,
            thickness: 1,
            color: p.outlineVariant.withValues(alpha: 0.6),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppTraceTokens.gutterMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTraceTokens.gutterLg,
                  0,
                  AppTraceTokens.gutterLg,
                  AppTraceTokens.gutterSm,
                ),
                child: Text(
                  title.toUpperCase(),
                  style: AppTraceTokens.labelSm(p.primary)
                      .copyWith(letterSpacing: 0.6),
                ),
              ),
              ...children,
            ],
          ),
        ),
      ],
    );
  }
}
