import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonCard`: a bordered surface with an
/// optional header row (title plus trailing slot).
class CommonCard extends StatelessWidget {
  final AppTracePalette palette;
  final Widget child;
  final String? title;
  final Widget? trailing;
  final EdgeInsetsGeometry contentPadding;

  const CommonCard({
    super.key,
    required this.palette,
    required this.child,
    this.title,
    this.trailing,
    this.contentPadding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final header = title;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      header,
                      style: AppTraceTokens.labelMd(p.primary),
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          Padding(padding: contentPadding, child: child),
        ],
      ),
    );
  }
}
