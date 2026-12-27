import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// One table or store card in the Local DB or Preference list.
class DbTableRow extends StatelessWidget {
  final AppTracePalette palette;
  final DbTable table;
  final VoidCallback onTap;

  const DbTableRow({
    super.key,
    required this.palette,
    required this.table,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    table.name,
                    style: AppTraceTokens.monoMd(p.onSurface),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    table.effectiveColumns.join(', '),
                    style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${table.rowCount} rows',
              style: AppTraceTokens.labelSm(p.primary),
            ),
          ],
        ),
      ),
    );
  }
}
