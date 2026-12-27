import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Overview label/value row with a fixed 116px label column.
class DetailDefinitionRow extends StatelessWidget {
  final String label;
  final String value;
  final AppTracePalette palette;
  final bool mono;

  const DetailDefinitionRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final valueStyle = mono
        ? AppTraceTokens.monoSm(palette.onSurface)
        : AppTraceTokens.bodyMd(palette.onSurface);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTraceTokens.gutterSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(
              label,
              style: AppTraceTokens.bodySm(palette.onSurfaceVariant),
            ),
          ),
          Expanded(child: Text(value, style: valueStyle)),
        ],
      ),
    );
  }
}
