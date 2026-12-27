import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Label/value row used inside detail section cards.
class DetailInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final AppTracePalette palette;

  const DetailInfoRow({
    super.key,
    required this.label,
    required this.value,
    required this.palette,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(color: palette.onSurfaceVariant, fontSize: 13),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(color: palette.onSurface, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
