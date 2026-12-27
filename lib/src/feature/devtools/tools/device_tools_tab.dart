import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/theme/apptrace_theme.dart';

import 'background_jobs_section.dart';
import 'device_info_section.dart';
import 'deeplink_section.dart';
import 'feature_flags_section.dart';
import 'file_browser_section.dart';
import 'layout_inspector_section.dart';
import 'quick_actions_section.dart';

/// Device Studio "Tools" tab, a 1:1 port of Android's `DeviceToolsScreen`.
class DeviceToolsTab extends StatelessWidget {
  final AppTracePalette palette;

  const DeviceToolsTab({super.key, required this.palette});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DeviceInfoSection(palette: palette),
          const SizedBox(height: 12),
          DeepLinkSection(palette: palette),
          const SizedBox(height: 12),
          QuickAppActionsSection(palette: palette),
          const SizedBox(height: 12),
          FileBrowserSection(palette: palette),
          const SizedBox(height: 12),
          FeatureFlagsSection(palette: palette),
          const SizedBox(height: 12),
          LayoutInspectorSection(palette: palette),
          const SizedBox(height: 12),
          BackgroundJobsSection(palette: palette),
        ],
      ),
    );
  }
}
