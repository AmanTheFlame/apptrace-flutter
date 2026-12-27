import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'db_table_logic.dart';

/// One row inside a table detail. Collapsed shows the values inline; expanded
/// replaces them with a key/value breakdown, matching the Android accordion.
class DbEntryRow extends StatelessWidget {
  final AppTracePalette palette;
  final int position;
  final Map<String, Object?> row;
  final bool masked;
  final bool expanded;
  final VoidCallback onTap;

  const DbEntryRow({
    super.key,
    required this.palette,
    required this.position,
    required this.row,
    required this.masked,
    required this.expanded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              child: Text('#$position', style: AppTraceTokens.labelSm(p.primary)),
            ),
            Expanded(
              child: expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final entry in row.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 112,
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Text(
                                      entry.key,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTraceTokens.monoSm(
                                        p.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    displayValue(entry.value, masked: masked),
                                    style: AppTraceTokens.monoSm(p.onSurface),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    )
                  : Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        for (final value in row.values)
                          Text(
                            displayValue(value, masked: masked),
                            style: AppTraceTokens.monoSm(p.onSurface),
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
