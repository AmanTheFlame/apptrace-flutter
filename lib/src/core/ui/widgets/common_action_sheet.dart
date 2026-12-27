import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'common_bottom_sheet.dart';
import 'common_sheet_action.dart';

/// Port of `apptrace-android`'s `CommonActionSheet`: a list of tinted action
/// rows inside a [CommonBottomSheet]. Tapping a row dismisses the sheet first
/// and then runs its action.
Future<void> showCommonActionSheet(
  BuildContext context, {
  required String title,
  required List<CommonSheetAction> actions,
  required AppTracePalette palette,
  String? subtitle,
  AppTraceStrings? strings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => CommonBottomSheet(
      title: title,
      subtitle: subtitle,
      palette: palette,
      strings: strings,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final action in actions) ...[
            _ActionRow(
              action: action,
              palette: palette,
              onTap: () {
                Navigator.of(ctx).pop();
                action.onClick();
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    ),
  );
}

class _ActionRow extends StatelessWidget {
  final CommonSheetAction action;
  final AppTracePalette palette;
  final VoidCallback onTap;

  const _ActionRow({
    required this.action,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final accent = action.tint ?? p.primary;
    final alpha = action.enabled ? 1.0 : 0.4;
    final sub = action.subtitle;
    return Material(
      color: p.surfaceContainerLow.withValues(alpha: alpha),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: p.outlineVariant.withValues(alpha: action.enabled ? 0.6 : 0.3),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: action.enabled ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: p.isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  action.icon,
                  size: 18,
                  color: accent.withValues(alpha: alpha),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: p.onSurface.withValues(alpha: alpha),
                      ),
                    ),
                    if (sub != null && sub.isNotEmpty)
                      Text(
                        sub,
                        style: TextStyle(
                          fontSize: 11,
                          color: p.onSurfaceVariant.withValues(alpha: alpha),
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: p.onSurfaceVariant.withValues(alpha: alpha),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
