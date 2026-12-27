import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_shimmer.dart';
import 'common_shimmer_bar.dart';

/// Skeleton list matching Feed rows: status badge, URL/title, host, and
/// timestamp/size. Mirrors Android `CommonFeedListShimmer`.
class CommonFeedListShimmer extends StatelessWidget {
  final AppTracePalette palette;
  final int itemCount;

  const CommonFeedListShimmer({
    super.key,
    required this.palette,
    this.itemCount = 7,
  });

  static const _titleFractions = [0.78, 0.62, 0.85, 0.56, 0.74, 0.68, 0.82];
  static const _subFractions = [0.42, 0.35, 0.48, 0.38, 0.44, 0.32, 0.46];

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return CommonShimmer(
      palette: p,
      builder: (context, bar) => ColoredBox(
        color: p.surface,
        child: Column(
          children: [
            for (var idx = 0; idx < itemCount; idx++) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonShimmerBar(
                      color: bar,
                      width: 48,
                      height: 24,
                      radius: 6,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        children: [
                          CommonShimmerBar(
                            color: bar,
                            height: 14,
                            widthFactor:
                                _titleFractions[idx % _titleFractions.length],
                          ),
                          const SizedBox(height: 8),
                          CommonShimmerBar(
                            color: bar,
                            height: 11,
                            widthFactor:
                                _subFractions[idx % _subFractions.length],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              CommonShimmerBar(color: bar, width: 64, height: 10),
                              const SizedBox(width: 12),
                              CommonShimmerBar(color: bar, width: 44, height: 10),
                              const SizedBox(width: 12),
                              CommonShimmerBar(color: bar, width: 40, height: 10),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: p.outlineVariant.withValues(alpha: 0.45),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
