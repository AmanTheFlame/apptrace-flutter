import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// One table or store card in the Local DB or Preference list.
class DbTableRow extends StatelessWidget {
  final AppTracePalette palette;
  final DbTable table;
  final String rowsLabel;
  final String storeLabel;
  final VoidCallback onTap;

  const DbTableRow({
    super.key,
    required this.palette,
    required this.table,
    required this.rowsLabel,
    required this.storeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(table.name, style: AppTraceTokens.monoMd(p.onSurface)),
                  const SizedBox(height: AppTraceTokens.gutterXs),
                  Text(
                    table.effectiveColumns.join(', '),
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTraceTokens.gutterMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  storeLabel,
                  style: AppTraceTokens.labelXs(p.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(rowsLabel, style: AppTraceTokens.monoSm(p.primary)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
