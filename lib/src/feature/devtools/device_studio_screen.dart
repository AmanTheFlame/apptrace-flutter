import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/common/l10n/apptrace_strings.dart';
import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:apptrace_flutter/src/feature/compose/compose_tab.dart';
import 'package:apptrace_flutter/src/feature/leaks/leaks_tab.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_tab.dart';
import 'package:apptrace_flutter/src/feature/logcat/logcat_tab.dart';
import 'package:apptrace_flutter/src/feature/profiler/profiler_tab.dart';

import 'devtools_strings.dart';
import 'studio/studio_bottom_nav_item.dart';
import 'studio/studio_labels.dart';
import 'studio/studio_more_tools_sheet.dart';
import 'studio/studio_screens_tab.dart';
import 'studio/studio_tab.dart';
import 'tools/device_tools_tab.dart';

/// Device Studio screen mirroring Android `DeviceStudioScreen`: Logcat, Leaks,
/// Profiler, Compose, Lifecycle, Tools, and Screens, with the first four in the
/// bottom bar and the rest under More.
class AppTraceDeviceStudioScreen extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final AppTraceStrings? strings;

  const AppTraceDeviceStudioScreen({
    super.key,
    required this.palette,
    this.strings,
  });

  /// Convenience helper to open Device Studio onto the nearest [Navigator].
  static Future<void> open(BuildContext context, AppTracePalette palette) {
    return Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => AppTraceDeviceStudioScreen(palette: palette),
      ),
    );
  }

  @override
  ConsumerState<AppTraceDeviceStudioScreen> createState() =>
      _AppTraceDeviceStudioScreenState();
}

class _AppTraceDeviceStudioScreenState
    extends ConsumerState<AppTraceDeviceStudioScreen> {
  static const _primaryTabs = [
    StudioTab.logcat,
    StudioTab.leaks,
    StudioTab.profiler,
    StudioTab.compose,
  ];
  static const _overflowTabs = [
    StudioTab.lifecycle,
    StudioTab.tools,
    StudioTab.screens,
  ];

  StudioTab _selected = StudioTab.logcat;
  bool _searchVisible = false;
  int _clearTrigger = 0;

  AppTraceLanguage get _language =>
      widget.strings?.language ?? ref.read(appTraceSettingsProvider).language;

  StudioLabels get _labels => StudioLabels.of(_language);

  DevtoolsStrings get _devtools => DevtoolsStrings.of(_language);

  void _selectTab(StudioTab tab) {
    FocusScope.of(context).unfocus();
    setState(() {
      _selected = tab;
      _searchVisible = false;
      _clearTrigger = 0;
    });
  }

  Future<void> _openMore() async {
    FocusScope.of(context).unfocus();
    final picked = await showStudioMoreToolsSheet(
      context: context,
      tabs: _overflowTabs,
      selected: _selected,
      labels: _labels,
      devtoolsStrings: _devtools,
      palette: widget.palette,
      strings: widget.strings,
    );
    if (picked != null && mounted) _selectTab(picked);
  }

  void _toggleSearch() {
    final next = !_searchVisible;
    if (!next) FocusScope.of(context).unfocus();
    setState(() => _searchVisible = next);
  }

  void _clear() {
    FocusScope.of(context).unfocus();
    setState(() => _clearTrigger++);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appTraceSettingsProvider);
    final p = widget.palette;
    final labels = _labels;
    final devtools = _devtools;
    final headerIconTint = p.isDark ? p.onSurface : p.onPrimary;

    return CommonScaffold(
      palette: p,
      strings: widget.strings,
      title: devtools.core.deviceStudio,
      subtitle: _selected.label(labels),
      onBack: () => Navigator.of(context).maybePop(),
      actions: [
        if (_selected.supportsSearch)
          IconButton(
            tooltip: _searchVisible ? labels.closeSearch : labels.search,
            onPressed: _toggleSearch,
            icon: Icon(
              _searchVisible ? Icons.close_rounded : Icons.search_rounded,
              color: headerIconTint,
            ),
          ),
        if (_selected.supportsClear)
          IconButton(
            tooltip: labels.clear,
            onPressed: _clear,
            icon: Icon(Icons.delete_sweep_rounded, color: headerIconTint),
          ),
      ],
      bottomBar: _buildBottomBar(p, labels),
      child: ColoredBox(
        color: p.surface,
        child: KeyedSubtree(
          key: ValueKey(_selected),
          child: _buildBody(p, labels, devtools),
        ),
      ),
    );
  }

  Widget _buildBottomBar(AppTracePalette p, StudioLabels labels) {
    final overflowSelected = _overflowTabs.contains(_selected);
    return ColoredBox(
      color: p.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Divider(height: 1, thickness: 1, color: p.outlineVariant),
            Row(
              children: [
                for (final tab in _primaryTabs)
                  Expanded(
                    child: StudioBottomNavItem(
                      label: tab.label(labels),
                      icon: tab.icon,
                      selected: _selected == tab,
                      palette: p,
                      onTap: () => _selectTab(tab),
                    ),
                  ),
                Expanded(
                  child: StudioBottomNavItem(
                    label: labels.more,
                    icon: Icons.more_horiz_rounded,
                    selected: overflowSelected,
                    palette: p,
                    onTap: _openMore,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    AppTracePalette p,
    StudioLabels labels,
    DevtoolsStrings devtools,
  ) {
    return switch (_selected) {
      StudioTab.logcat => LogcatTab(
        palette: p,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
      StudioTab.leaks => LeaksTab(
        palette: p,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
      StudioTab.profiler => ProfilerTab(
        palette: p,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
      StudioTab.compose => ComposeTab(
        palette: p,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
      StudioTab.lifecycle => LifecycleTab(
        palette: p,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
      StudioTab.tools => DeviceToolsTab(palette: p, strings: devtools),
      StudioTab.screens => StudioScreensTab(
        palette: p,
        labels: labels,
        searchVisible: _searchVisible,
        clearTrigger: _clearTrigger,
      ),
    };
  }
}
