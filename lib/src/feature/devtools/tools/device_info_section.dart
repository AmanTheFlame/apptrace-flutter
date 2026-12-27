import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import '../devtools_strings.dart';
import 'device_info_collector.dart';
import 'tools_section_card.dart';
import 'tools_snackbar.dart';

class DeviceInfoSection extends StatelessWidget {
  final AppTracePalette palette;
  final DevtoolsStrings strings;

  const DeviceInfoSection({super.key, required this.palette, required this.strings});

  @override
  Widget build(BuildContext context) {
    final s = strings;
    final snapshot = DeviceInfoCollector.collect(context);
    return ToolsSectionCard(
      title: s.deviceInfoTitle,
      palette: palette,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            s.deviceReportLabel,
            style: TextStyle(fontSize: 12, color: palette.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          SelectableText(
            snapshot.toReportText(),
            style: TextStyle(fontSize: 12, color: palette.onSurface),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: snapshot.toReportText()));
              showToolsMessage(context, s.copied);
            },
            child: Text(s.copyReport),
          ),
        ],
      ),
    );
  }
}
