import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';
import 'logcat_strings.dart';
import 'logcat_entry.dart';

/// Single Logcat line. Port of Android `LogcatRow`: collapsed shows the level,
/// tag, timestamp, and a two-line message; expanded shows the raw line in a
/// scrollable selectable box with a Copy action.
class LogcatRow extends StatelessWidget {
  final LogcatEntry entry;
  final bool expanded;
  final AppTracePalette palette;
  final LogcatStrings strings;
  final VoidCallback onToggleExpand;
  final VoidCallback onCopy;

  const LogcatRow({
    super.key,
    required this.entry,
    required this.expanded,
    required this.palette,
    required this.strings,
    required this.onToggleExpand,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final levelColor = switch (entry.level) {
      'E' || 'A' || 'F' => p.error,
      'W' => p.warning,
      'I' => p.success,
      _ => p.onSurfaceVariant,
    };
    final dividerColor = p.outlineVariant.withValues(alpha: 0.6);
    const mono = TextStyle(
      fontSize: 12,
      fontFamilyFallback: AppTraceTokens.monoFallback,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: expanded
              ? p.surfaceContainerLow.withValues(alpha: 0.6)
              : p.surface,
          child: InkWell(
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 16,
                        child: Text(
                          entry.level,
                          style: mono.copyWith(
                            fontWeight: FontWeight.w700,
                            color: levelColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Text(
                                      entry.tag,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: mono.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: levelColor,
                                      ),
                                    ),
                                  ),
                                ),
                                if (entry.timestamp.isNotEmpty)
                                  Text(
                                    entry.timestamp,
                                    style: mono.copyWith(
                                      color: p.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            if (!expanded)
                              Text(
                                entry.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: mono.copyWith(color: p.onSurface),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (expanded) ...[
                    const SizedBox(height: 4),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: dividerColor),
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(8),
                        child: SizedBox(
                          width: double.infinity,
                          child: SelectableText(
                            entry.raw,
                            style: mono.copyWith(color: p.onSurface),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onCopy,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 4),
                              child: Icon(
                                Icons.copy_rounded,
                                size: 16,
                                color: p.primary,
                              ),
                            ),
                            Text(
                              strings.copy,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.primary,
                              ),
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
        ),
        Divider(height: 1, thickness: 1, color: dividerColor),
      ],
    );
  }
}
