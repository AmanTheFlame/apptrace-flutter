import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

class SettingsSectionHeader extends StatelessWidget {
  final AppTracePalette palette;
  final String title;

  const SettingsSectionHeader({
    super.key,
    required this.palette,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: AppTraceTokens.labelXs(palette.primary).copyWith(letterSpacing: 0.8),
      ),
    );
  }
}
