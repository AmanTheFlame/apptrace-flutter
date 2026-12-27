import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'lock_app_icon.dart';

/// Centered app icon, headline and supporting copy at the top of the lock hero.
class LockVerifyHeader extends StatelessWidget {
  final AppTracePalette palette;
  final String headline;
  final String subtitle;

  const LockVerifyHeader({
    super.key,
    required this.palette,
    required this.headline,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      children: [
        const LockAppIcon(),
        const SizedBox(height: AppTraceTokens.gutterMd),
        Text(
          headline,
          textAlign: TextAlign.center,
          style: AppTraceTokens.headlineMd(p.onSurface),
        ),
        const SizedBox(height: AppTraceTokens.gutterXs),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTraceTokens.bodyMd(p.onSurfaceVariant),
        ),
      ],
    );
  }
}
