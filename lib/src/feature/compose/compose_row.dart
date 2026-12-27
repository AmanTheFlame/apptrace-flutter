import 'package:flutter/material.dart';

import '../../core/ui/theme/apptrace_theme.dart';
import 'compose_colors.dart';
import 'recomposition_tracker.dart';

class ComposeRow extends StatelessWidget {
  final RecompositionEntry entry;
  final AppTracePalette palette;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const ComposeRow({
    super.key,
    required this.entry,
    required this.palette,
    required this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final badgeColor = composeBadgeColor(p, entry.stability);
    final meta = StringBuffer();
    if (entry.tag.trim().isNotEmpty) {
      meta
        ..write(entry.tag)
        ..write(' • ');
    }
    meta.write(composeRateLabel(entry.ratePerSecond));
    if (entry.avgIntervalMs > 0) {
      meta
        ..write(' • avg ')
        ..write(entry.avgIntervalMs)
        ..write(' ms');
    }

    return InkWell(
      onTap: onTap,
      onLongPress: onCopy,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      Flexible(
                        child: Text(
                          entry.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTraceTokens.monoSm(
                            p.onSurface,
                          ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          entry.stability.label,
                          style: AppTraceTokens.monoSm(
                            badgeColor,
                          ).copyWith(fontSize: 10, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    meta.toString(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTraceTokens.monoSm(p.onSurfaceVariant)
                        .copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${entry.count}×',
              style: AppTraceTokens.monoSm(badgeColor)
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
