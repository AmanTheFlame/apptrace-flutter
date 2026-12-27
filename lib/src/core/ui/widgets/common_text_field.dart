import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';

/// Port of `apptrace-android`'s `CommonTextField`: 12dp radius outlined field
/// with a 12sp label and placeholder. Single-line unless [singleLine] is false.
class CommonTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String label;
  final AppTracePalette palette;
  final String? placeholder;
  final bool singleLine;
  final ValueChanged<String>? onChanged;

  const CommonTextField({
    super.key,
    required this.label,
    required this.palette,
    this.controller,
    this.placeholder,
    this.singleLine = true,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
      borderSide: BorderSide(color: p.outlineVariant),
    );
    return TextField(
      controller: controller,
      onChanged: onChanged,
      minLines: 1,
      maxLines: singleLine ? 1 : 5,
      style: TextStyle(fontSize: 14, color: p.onSurface),
      decoration: InputDecoration(
        labelText: label,
        hintText: placeholder,
        labelStyle: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
        hintStyle: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
        filled: true,
        fillColor: p.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: p.primary),
        ),
      ),
    );
  }
}
