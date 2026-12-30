import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// One SharedPreferences key: the key name with its stored value on the trailing side.
class DbPrefKeyRow extends StatelessWidget {
  final AppTracePalette palette;
  final String prefKey;
  final String value;
  final String storeLabel;
  final VoidCallback onTap;

  const DbPrefKeyRow({
    super.key,
    required this.palette,
    required this.prefKey,
    required this.value,
    required this.storeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final valueColor = value == 'true' || value == 'false'
        ? p.success
        : num.tryParse(value) != null
        ? p.onSurfaceVariant
        : p.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTraceTokens.gutterMd,
          vertical: AppTraceTokens.gutterMd,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                prefKey,
                style: AppTraceTokens.monoSm(p.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppTraceTokens.gutterMd),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    storeLabel,
                    style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: AppTraceTokens.monoSm(valueColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
