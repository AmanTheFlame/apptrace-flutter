import 'package:flutter/material.dart';

import '../../core/ui/apptrace_core_ui.dart';

/// Compact 12sp semibold text action used in the Leaks summary bar.
class LeaksActionText extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const LeaksActionText({
    super.key,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTraceTokens.gutterSm,
          vertical: AppTraceTokens.gutterXs,
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
