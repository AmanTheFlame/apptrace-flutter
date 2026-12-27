import 'package:flutter/material.dart';

/// Single rounded placeholder bar used inside AppTrace skeletons. Give either
/// a fixed [width] or a [widthFactor] of the parent.
class CommonShimmerBar extends StatelessWidget {
  final Color color;
  final double height;
  final double? width;
  final double? widthFactor;
  final double radius;

  const CommonShimmerBar({
    super.key,
    required this.color,
    required this.height,
    this.width,
    this.widthFactor,
    this.radius = 4,
  });

  @override
  Widget build(BuildContext context) {
    final bar = Container(
      width: widthFactor == null ? width : null,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    if (widthFactor == null) return bar;
    return FractionallySizedBox(widthFactor: widthFactor, child: bar);
  }
}
