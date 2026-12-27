import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Two-column `dt`/`dd` row of the event summary: a fixed 116px label column
/// followed by the value.
class EventSummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final AppTracePalette palette;
  final TextStyle? valueStyle;
  final double topPadding;

  const EventSummaryRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
    this.valueStyle,
    this.topPadding = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(
              label,
              style: AppTraceTokens.titleMd(palette.onSurface),
            ),
          ),
          const SizedBox(width: AppTraceTokens.gutterMd),
          Expanded(
            child: Text(
              value,
              style:
                  valueStyle ??
                  AppTraceTokens.bodyMd(palette.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
