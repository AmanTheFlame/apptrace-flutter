import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Inline `label-sm` primary-colored text link shown under a settings row.
class SettingsLink extends StatelessWidget {
  final AppTracePalette palette;
  final String label;
  final VoidCallback onTap;

  const SettingsLink({
    super.key,
    required this.palette,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppTraceTokens.gutterXs),
        child: Text(label, style: AppTraceTokens.labelSm(palette.primary)),
      ),
    );
  }
}
