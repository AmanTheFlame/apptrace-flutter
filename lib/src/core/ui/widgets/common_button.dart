import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonButton`: filled, 10dp radius, 12sp
/// SemiBold single-line label, with palette-driven disabled colors.
class CommonButton extends StatelessWidget {
  final String label;
  final AppTracePalette palette;
  final VoidCallback? onClick;
  final Color? containerColor;
  final bool enabled;

  const CommonButton({
    super.key,
    required this.label,
    required this.palette,
    this.onClick,
    this.containerColor,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final isEnabled = enabled && onClick != null;
    return FilledButton(
      onPressed: isEnabled ? onClick : null,
      style: FilledButton.styleFrom(
        backgroundColor: containerColor ?? p.primary,
        foregroundColor: p.onPrimary,
        disabledBackgroundColor: p.disabledContainerColor,
        disabledForegroundColor: p.disabledContentColor,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
