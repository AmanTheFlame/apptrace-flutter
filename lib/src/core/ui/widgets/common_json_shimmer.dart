import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_shimmer.dart';
import 'common_shimmer_bar.dart';

/// Skeleton for a JSON tree body while it is being prepared. Mirrors Android
/// `CommonJsonShimmer`: eight indented lines with a 0.35–0.85 alpha pulse.
class CommonJsonShimmer extends StatelessWidget {
  final AppTracePalette palette;
  final int lineCount;

  const CommonJsonShimmer({
    super.key,
    required this.palette,
    this.lineCount = 8,
  });

  static const _fractions = [0.45, 0.82, 0.68, 0.90, 0.56, 0.76, 0.62, 0.40];
  static const _indents = [0.0, 14.0, 28.0, 14.0];

  @override
  Widget build(BuildContext context) {
    return CommonShimmer(
      palette: palette,
      minAlpha: 0.35,
      maxAlpha: 0.85,
      builder: (context, bar) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            for (var idx = 0; idx < lineCount; idx++) ...[
              if (idx > 0) const SizedBox(height: 10),
              Padding(
                padding: EdgeInsets.only(
                  left: _indents[idx % _indents.length],
                ),
                child: CommonShimmerBar(
                  color: bar,
                  height: 12,
                  widthFactor: _fractions[idx % _fractions.length],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
