import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';

/// Titled card that stacks its rows vertically.
class DetailSectionCard extends StatelessWidget {
  final String title;
  final AppTracePalette palette;
  final List<Widget> children;

  const DetailSectionCard({
    super.key,
    required this.title,
    required this.palette,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return CommonCard(
      palette: palette,
      title: title,
      contentPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
