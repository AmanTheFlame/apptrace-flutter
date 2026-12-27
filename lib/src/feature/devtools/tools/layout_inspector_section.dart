import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'device_tools_notifier.dart';
import 'layout_inspector_helper.dart';
import 'tools_section_card.dart';
import 'tools_snackbar.dart';
import '../devtools_strings.dart';

class LayoutInspectorSection extends ConsumerWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const LayoutInspectorSection({
    super.key,
    required this.palette,
    required this.strings,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final s = strings;
    final tree = ref.watch(deviceToolsProvider.select((state) => state.layoutTree));
    return ToolsSectionCard(
      title: s.layoutTitle,
      palette: p,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OutlinedButton(
                onPressed: () {
                  final nodes = LayoutInspectorHelper.captureTree(context);
                  ref
                      .read(deviceToolsProvider.notifier)
                      .setLayoutNodes(nodes, strings: s);
                },
                child: Text(s.captureTree),
              ),
              if (tree != null) ...[
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: tree));
                    showToolsMessage(context, s.copied);
                  },
                  child: Text(s.copy),
                ),
              ],
            ],
          ),
          if (tree != null) ...[
            const SizedBox(height: 10),
            Text(
              s.layoutTreeLabel,
              style: TextStyle(fontSize: 12, color: p.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            SelectableText(
              tree,
              style: TextStyle(fontSize: 12, fontFamily: 'monospace', color: p.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}
