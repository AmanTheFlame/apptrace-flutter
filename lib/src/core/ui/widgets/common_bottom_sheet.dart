import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import '../../common/l10n/apptrace_strings.dart';

/// Port of `apptrace-android`'s `CommonBottomSheet` body: a rounded floating
/// surface with a drag handle, title and optional subtitle, close button,
/// divider, and content. Present it inside `showModalBottomSheet` with a
/// transparent background.
class CommonBottomSheet extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final Widget child;
  final String? subtitle;
  final AppTraceStrings? strings;

  const CommonBottomSheet({
    super.key,
    required this.title,
    required this.palette,
    required this.child,
    this.subtitle,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings ?? AppTraceStrings.english;
    final sub = subtitle;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: p.outlineVariant.withValues(alpha: 0.5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x28000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 32,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: p.outlineVariant,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppTraceTokens.titleLg(p.onSurface),
                          ),
                          if (sub != null && sub.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              sub,
                              style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: s.actionClose,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: p.onSurfaceVariant,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 10),
                  child: Divider(
                    height: 1,
                    color: p.outlineVariant.withValues(alpha: 0.6),
                  ),
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
