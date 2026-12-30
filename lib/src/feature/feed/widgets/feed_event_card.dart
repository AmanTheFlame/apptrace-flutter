import 'package:flutter/material.dart';


import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_tones.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_row_badge.dart';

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
    final blocked = event.blockedMs != null ? AppTraceFormat.duration(event.blockedMs) : '--';
    final stackFrames = _stackFrameCount(event.stackTrace);
    final rightMeta = stackFrames > 0 ? '$stackFrames frames' : event.badgeLabel;
    final source = event.subtitle.trim().isNotEmpty
        ? event.subtitle.trim()
        : (event.meta.trim().isNotEmpty ? event.meta.trim() : event.secondaryLabel);
    final icon = event.type == TraceEventType.event
        ? Icons.info_outline_rounded
        : Icons.bug_report_outlined;
    final iconColor = event.type == TraceEventType.event ? p.info : tone;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: feedRowBackground(p, isSelected: isSelected),
        border: Border(bottom: BorderSide(color: feedRowDividerColor(p))),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: compact ? 8 : 12,
        ),
        child: compact
            ? _buildCompact(tone, titleColor, time, blocked, rightMeta)
            : _buildRegular(
                tone,
                titleColor,
                source,
                icon,
                iconColor,
                time,
                blocked,
                rightMeta,
              ),
      ),
    );
  }

  Widget _buildCompact(
    Color tone,
    Color titleColor,
    String time,
    String blocked,
    String rightMeta,
  ) {
    final p = palette;
    final meta = [time, blocked, rightMeta].where((s) => s.isNotEmpty).join(' • ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FeedRowBadge(
          text: eventBadge(event),
          style: feedCompactBadgeStyle(tone),
          width: 40,
          showUnseenDot: !isSeen,
          dotColor: p.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTraceTokens.monoSm(titleColor),
              ),
              Text(
                meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: feedCompactMetaStyle(p.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRegular(
    Color tone,
    Color titleColor,
    String source,
    IconData icon,
    Color iconColor,
    String time,
    String blocked,
    String rightMeta,
  ) {
    final p = palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FeedRowBadge(
          text: eventBadge(event),
          style: AppTraceTokens.titleMd(tone).copyWith(fontSize: 16),
          width: 44,
          showUnseenDot: !isSeen,
          dotColor: p.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.title,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: AppTraceTokens.titleMd(titleColor),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 14, color: iconColor),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      source,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      time,
                      style: AppTraceTokens.bodySm(
                        p.onSurfaceVariant,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      blocked,
                      textAlign: TextAlign.center,
                      style: AppTraceTokens.bodySm(
                        p.onSurfaceVariant,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rightMeta,
                      textAlign: TextAlign.end,
                      style: AppTraceTokens.bodySm(
                        p.onSurfaceVariant,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _stackFrameCount(String? stackTrace) {
    if (stackTrace == null || stackTrace.trim().isEmpty) return 0;
    return stackTrace
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .length;
  }
}
