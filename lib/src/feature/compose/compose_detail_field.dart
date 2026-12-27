import 'package:flutter/material.dart';

import '../../core/ui/theme/apptrace_theme.dart';

class ComposeDetailField extends StatelessWidget {
  final String label;
  final String value;
  final AppTracePalette palette;

  const ComposeDetailField({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: p.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: AppTraceTokens.monoSm(p.onSurface).copyWith(fontSize: 12),
        ),
      ],
    );
  }
}
