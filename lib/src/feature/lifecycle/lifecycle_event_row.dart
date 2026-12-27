import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_style.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/tracker/lifecycle_event_entry.dart';
import 'package:flutter/material.dart';

class LifecycleEventRow extends StatelessWidget {
  const LifecycleEventRow({
    super.key,
    required this.entry,
    required this.palette,
    required this.onTap,
    required this.onCopy,
  });

  final LifecycleEventEntry entry;
  final AppTracePalette palette;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final badgeColor = lifecycleBadgeColor(palette, entry.event);
    final duration = entry.durationMs;

    return InkWell(
      onTap: onTap,
      onLongPress: onCopy,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                child: Text(
                  entry.event,
                  maxLines: 1,
                  style: lifecycleMonoStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: palette.outlineVariant.withValues(alpha: 0.35),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          entry.kindLabel,
                          style: lifecycleMonoStyle(
                            color: palette.onSurfaceVariant,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            entry.activityName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: palette.onSurface,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        formatLifecycleTime(entry.timestampMillis),
                        style: lifecycleMonoStyle(
                          color: palette.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            entry.fullName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: lifecycleMonoStyle(
                              color: palette.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                      if (duration != null)
                        Text(
                          '$duration ms',
                          style: lifecycleMonoStyle(
                            color: palette.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
