import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import '../../common/l10n/apptrace_strings.dart';

/// Port of `apptrace-android`'s `CommonSearchField`: single-line 12dp outlined
/// field with a leading search icon and a clear button shown when non-empty.
class CommonSearchField extends StatelessWidget {
  final TextEditingController controller;
  final AppTracePalette palette;
  final String placeholder;
  final ValueChanged<String> onChanged;
  final bool autoFocus;
  final AppTraceStrings? strings;

  const CommonSearchField({
    super.key,
    required this.controller,
    required this.palette,
    required this.placeholder,
    required this.onChanged,
    this.autoFocus = false,
    this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final s = strings ?? AppTraceStrings.english;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
      borderSide: BorderSide(color: p.outlineVariant),
    );
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          controller: controller,
          autofocus: autoFocus,
          onChanged: onChanged,
          maxLines: 1,
          style: TextStyle(fontSize: 14, color: p.onSurface),
          decoration: InputDecoration(
            hintText: placeholder,
            hintStyle: TextStyle(fontSize: 13, color: p.onSurfaceVariant),
            hintMaxLines: 1,
            filled: true,
            fillColor: p.surface,
            prefixIcon: Icon(Icons.search_rounded, color: p.onSurfaceVariant),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: s.actionClearSearch,
                    icon: Icon(Icons.close_rounded, color: p.onSurfaceVariant),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: BorderSide(color: p.primary),
            ),
          ),
        );
      },
    );
  }
}
