import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

import 'curl_strings.dart';

/// Multi-line monospace input for the pasted cURL command.
class CurlInputField extends StatelessWidget {
  final AppTracePalette palette;
  final ValueChanged<String> onChanged;

  const CurlInputField({
    super.key,
    required this.palette,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      onChanged: onChanged,
      minLines: 8,
      maxLines: 18,
      style: AppTraceTokens.monoMd(p.onSurface),
      decoration: InputDecoration(
        labelText: CurlStrings.inputLabel,
        hintText: CurlStrings.inputPlaceholder,
        labelStyle: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
        floatingLabelStyle: TextStyle(fontSize: 11, color: p.primary),
        hintStyle: TextStyle(fontSize: 11, color: p.onSurfaceVariant),
        border: border(p.outline),
        enabledBorder: border(p.outline),
        focusedBorder: border(p.primary),
      ),
    );
  }
}
