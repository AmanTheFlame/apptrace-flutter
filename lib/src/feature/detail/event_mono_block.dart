import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Preformatted monospace block that scrolls horizontally instead of wrapping,
/// with selectable text.
class EventMonoBlock extends StatelessWidget {
  final String text;
  final Color color;

  const EventMonoBlock({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SelectableText(
        text,
        style: AppTraceTokens.monoSm(color).copyWith(height: 1.625),
      ),
    );
  }
}
