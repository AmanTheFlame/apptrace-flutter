import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_badge.dart';

/// Expandable grouped card used for grouped lists such as headers or rules.
/// Mirrors Android `CommonExpandableGroupCard`: an optional accent badge, a
/// monospace title (max 2 lines), an optional subtitle, a count label, and a
/// chevron. [highlighted] tints the header with the accent color. Content is
/// shown only while [expanded].
class CommonExpandableGroupCard extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final bool expanded;
  final VoidCallback onToggle;
  final Widget child;
  final String? subtitle;
  final String? countLabel;
  final String? badgeText;
  final Color? accentColor;
  final bool highlighted;

  const CommonExpandableGroupCard({
    super.key,
    required this.palette,
    required this.title,
    required this.expanded,
    required this.onToggle,
    required this.child,
    this.subtitle,
    this.countLabel,
    this.badgeText,
    this.accentColor,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final accent = accentColor ?? p.primary;
    final headerBg = highlighted
        ? accent.withValues(alpha: p.isDark ? 0.10 : 0.06)
        : p.surfaceContainerLow.withValues(alpha: 0.55);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(color: p.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColoredBox(
              color: headerBg,
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      if (badgeText != null) ...[
                        SizedBox(
                          width: 52,
                          child: CommonBadge(
                            text: badgeText,
                            contentColor: accent,
                            containerColor: accent.withValues(alpha: 0.14),
                            borderColor: accent.withValues(alpha: 0.28),
                            radius: 6,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTraceTokens.monoMd(p.onSurface).copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (subtitle != null)
                              Text(
                                subtitle!,
                                style: AppTraceTokens.bodySm(p.onSurfaceVariant)
                                    .copyWith(fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      if (countLabel != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          countLabel!,
                          style: AppTraceTokens.monoMd(p.onSurfaceVariant)
                              .copyWith(fontSize: 12),
                        ),
                      ],
                      const SizedBox(width: 4),
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        size: 18,
                        color: p.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (expanded) ...[
              Divider(
                height: 1,
                thickness: 1,
                color: p.outlineVariant.withValues(alpha: 0.6),
              ),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
