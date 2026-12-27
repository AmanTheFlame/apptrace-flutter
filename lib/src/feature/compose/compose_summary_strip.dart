import 'package:flutter/material.dart';

import '../../core/ui/theme/apptrace_theme.dart';
import 'compose_strings.dart';

class ComposeSummaryStrip extends StatelessWidget {
  final int trackedCount;
  final int unstableCount;
  final AppTracePalette palette;
  final ComposeStrings strings;

  const ComposeSummaryStrip({
    super.key,
    required this.trackedCount,
    required this.unstableCount,
    required this.palette,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return Container(
      color: p.surfaceContainerLow.withValues(alpha: 0.6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            strings.trackedCount(trackedCount),
            style: AppTraceTokens.monoSm(p.onSurfaceVariant)
                .copyWith(fontSize: 11),
          ),
          Text(
            strings.unstableCount(unstableCount),
            style: AppTraceTokens.monoSm(
              unstableCount > 0 ? p.error : p.success,
            ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
