import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/common/apptrace_core_common.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/feed/feed_strings.dart';
import 'package:apptrace_flutter/src/feature/feed/util/feed_tones.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_row_badge.dart';

/// HTTP feed row in compact or regular density (Android `NetworkFeedCard`).
class FeedNetworkCard extends StatelessWidget {
  final NetworkLog log;
  final AppTracePalette palette;
  final AppTraceStrings strings;
  final bool compact;
  final bool isSeen;
  final bool isSelected;

  const FeedNetworkCard({
    super.key,
    required this.log,
    required this.palette,
    required this.strings,
    required this.compact,
    required this.isSeen,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final toneKind = networkTone(log);
    final tone = p.toneFg(toneKind);
    final badge = networkBadge(log, FeedStrings.of(strings.language));
    final time = AppTraceFormat.time(log.requestTime);
    final size = AppTraceFormat.bytes(log.totalSizeBytes);
    final duration = AppTraceFormat.duration(log.durationMs);
    final endpoint = '${log.method.toUpperCase()} ${log.path}';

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
            ? _buildCompact(toneKind, badge, endpoint, time, size, duration)
            : _buildRegular(tone, badge, endpoint, time, size, duration),
      ),
    );
  }

  Widget _buildCompact(
    AppTraceTone toneKind,
    String badge,
    String endpoint,
    String time,
    String size,
    String duration,
  ) {
    final p = palette;
    final tone = p.toneFg(toneKind);
    final endpointColor =
        toneKind == AppTraceTone.warning || toneKind == AppTraceTone.error
        ? tone
        : p.onSurface;
    final meta = [
      if (log.isMocked) strings.badgeMocked else log.host,
      time,
      duration,
      size,
    ].where((s) => s.isNotEmpty).join(' • ');
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FeedRowBadge(
          text: badge,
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
                endpoint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTraceTokens.monoSm(endpointColor),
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
    String badge,
    String endpoint,
    String time,
    String size,
    String duration,
  ) {
    final p = palette;
    final secure = log.uri?.scheme == 'https';
    final lockColor = secure ? p.info : p.warning;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 44,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTraceTokens.titleMd(tone).copyWith(fontSize: 16),
                ),
                if (!isSeen) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: p.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                endpoint,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
                style: AppTraceTokens.titleMd(p.onSurface),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    secure ? Icons.lock_outline : Icons.lock_open_outlined,
                    size: 14,
                    color: lockColor,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      log.host,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ),
                  if (log.isMocked) ...[
                    const SizedBox(width: 8),
                    Text(
                      strings.badgeMocked,
                      style: AppTraceTokens.labelXs(p.primary),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      time,
                      style: AppTraceTokens.bodySm(
                        log.isCached && !log.isMocked
                            ? p.info
                            : p.onSurfaceVariant,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      duration,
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
                      size,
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
}
