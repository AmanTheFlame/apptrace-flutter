import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_shimmer.dart';
import 'common_shimmer_bar.dart';

/// Skeleton card list matching the Mocks and Database screens. Mirrors Android
/// `CommonCardListShimmer`.
class CommonCardListShimmer extends StatelessWidget {
  final AppTracePalette palette;
  final int itemCount;

  const CommonCardListShimmer({
    super.key,
    required this.palette,
    this.itemCount = 5,
  });

  static const _titleFractions = [0.65, 0.78, 0.52, 0.70, 0.60];

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return CommonShimmer(
      palette: p,
      builder: (context, bar) => ColoredBox(
        color: p.surface,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              for (var idx = 0; idx < itemCount; idx++) ...[
                if (idx > 0) const SizedBox(height: 10),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.surface,
                    borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
                    border: Border.all(
                      color: p.outlineVariant.withValues(alpha: 0.55),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: CommonShimmerBar(
                                color: bar,
                                height: 14,
                                widthFactor: _titleFractions[
                                    idx % _titleFractions.length],
                              ),
                            ),
                            const SizedBox(width: 8),
                            CommonShimmerBar(
                              color: bar,
                              width: 48,
                              height: 18,
                              radius: 6,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        CommonShimmerBar(
                          color: bar,
                          height: 11,
                          widthFactor: 0.40,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
