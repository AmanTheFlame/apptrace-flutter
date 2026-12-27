import 'package:flutter/material.dart';

import '../../../core/ui/theme/apptrace_theme.dart';
import '../../../core/ui/widgets/common_tab_bar.dart';
import '../../../core/ui/widgets/common_tab_item.dart';
import '../../compose/compose_tab.dart';
import '../../lifecycle/lifecycle_tab.dart';
import 'studio_labels.dart';

/// Android `ScreensStudioPlugin`: Lifecycle and Compose sub-tabs in one pager.
class StudioScreensTab extends StatefulWidget {
  final AppTracePalette palette;
  final StudioLabels labels;
  final bool searchVisible;
  final int clearTrigger;

  const StudioScreensTab({
    super.key,
    required this.palette,
    required this.labels,
    required this.searchVisible,
    required this.clearTrigger,
  });

  @override
  State<StudioScreensTab> createState() => _StudioScreensTabState();
}

class _StudioScreensTabState extends State<StudioScreensTab> {
  final PageController _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectPage(int index) {
    _pageController.animateToPage(
      index,
      duration: AppTraceTokens.surfaceEnter,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Column(
      children: [
        CommonTabBar(
          tabs: [
            CommonTabItem(label: widget.labels.lifecycle),
            CommonTabItem(label: widget.labels.compose),
          ],
          selectedIndex: _page,
          palette: p,
          onTabSelected: _selectPage,
        ),
        Expanded(
          child: PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _page = index),
            children: [
              LifecycleTab(
                palette: p,
                searchVisible: widget.searchVisible,
                clearTrigger: widget.clearTrigger,
              ),
              ComposeTab(
                palette: p,
                searchVisible: widget.searchVisible,
                clearTrigger: widget.clearTrigger,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
