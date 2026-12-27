import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonOutlinedButton`: 10dp radius, outline
/// border that fades when disabled, tinted label (primary by default).
class CommonOutlinedButton extends StatelessWidget {
  final String label;
  final AppTracePalette palette;
  final VoidCallback? onClick;
  final Color? tint;
  final bool enabled;

  const CommonOutlinedButton({
    super.key,
    required this.label,
    required this.palette,
    this.onClick,
    this.tint,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final isEnabled = enabled && onClick != null;
    final contentColor = tint ?? p.primary;
    return OutlinedButton(
      onPressed: isEnabled ? onClick : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: contentColor,
        disabledForegroundColor: p.disabledContentColor,
        side: BorderSide(
          color: p.outlineVariant.withValues(alpha: isEnabled ? 1 : 0.5),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
