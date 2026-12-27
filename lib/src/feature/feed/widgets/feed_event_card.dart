import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_tones.dart';

/// Crash, ANR, and event feed row in compact or regular density (Android `EventFeedCard`).
class FeedEventCard extends StatelessWidget {
  final TraceEvent event;
  final AppTracePalette palette;
  final bool compact;
  final bool isSeen;
  final bool isSelected;

  const FeedEventCard({
    super.key,
    required this.event,
    required this.palette,
    required this.compact,
    required this.isSeen,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final tone = p.toneFg(eventTone(event));
    final titleColor = event.type == TraceEventType.event ? p.onSurface : tone;
    final time = AppTraceFormat.time(event.timestamp);
    final blocked = event.blockedMs != null ? '${event.blockedMs} ms' : '';
    final metaLine = [
      time,
      blocked,
      event.meta,
    ].where((s) => s.isNotEmpty).join(' • ');

    final badge = Text(eventBadge(event), style: AppTraceTokens.labelXs(tone));
    final unseenDot = isSeen
        ? null
        : Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: p.primary, shape: BoxShape.circle),
          );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          event.title,
          maxLines: compact ? 1 : 3,
          overflow: TextOverflow.ellipsis,
          style: AppTraceTokens.monoSm(titleColor),
        ),
        if (metaLine.isNotEmpty)
          Text(
            metaLine,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTraceTokens.labelXs(p.onSurfaceVariant),
          ),
      ],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: feedRowBackground(p, isSelected: isSelected, isSeen: isSeen),
        border: Border(bottom: BorderSide(color: p.outlineVariant)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 8 : 12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: compact ? 40 : 44,
              child: Row(
                children: [
                  badge,
                  if (unseenDot != null) ...[
                    const SizedBox(width: 4),
                    unseenDot,
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
