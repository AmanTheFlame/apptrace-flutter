import 'package:flutter/material.dart';

/// Left-column status badge of a feed row with an optional unseen dot.
///
/// The text scales down to fit [width] so long labels such as `CRASH` stay on one line.
class FeedRowBadge extends StatelessWidget {
  final String text;
  final TextStyle style;
  final double width;
  final bool showUnseenDot;
  final Color dotColor;

  const FeedRowBadge({
    super.key,
    required this.text,
    required this.style,
    required this.width,
    required this.showUnseenDot,
    required this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(text, maxLines: 1, style: style),
            ),
          ),
          if (showUnseenDot) ...[
            const SizedBox(width: 4),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
