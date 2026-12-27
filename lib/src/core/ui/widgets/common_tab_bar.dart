import 'package:flutter/material.dart';

import '../theme/apptrace_theme.dart';
import 'common_tab_cell.dart';
import 'common_tab_item.dart';

/// Port of `apptrace-android`'s `CommonTabBar`.
///
/// - 1 to 3 tabs divide the width evenly.
/// - More than 3 tabs use a width of `maxWidth / 3.5`, and the list scrolls so
///   the selected tab stays visible, like Android's `LazyRow` behavior.
class CommonTabBar extends StatefulWidget {
  final List<CommonTabItem> tabs;
  final int selectedIndex;
  final AppTracePalette palette;
  final ValueChanged<int> onTabSelected;

  const CommonTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.palette,
    required this.onTabSelected,
  });

  @override
  State<CommonTabBar> createState() => _CommonTabBarState();
}

class _CommonTabBarState extends State<CommonTabBar> {
  final ScrollController _controller = ScrollController();
  late int _previousSelected = _safeSelected;

  int get _safeSelected =>
      widget.selectedIndex.clamp(0, widget.tabs.length - 1).toInt();

  @override
  void didUpdateWidget(covariant CommonTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _scrollToSelected();
    }
  }

  void _scrollToSelected() {
    final selected = _safeSelected;
    final target = switch (selected) {
      0 => 0,
      _ when selected < _previousSelected => selected - 1,
      _ => selected,
    }.clamp(0, widget.tabs.length - 1).toInt();
    _previousSelected = selected;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients) return;
      final tabWidth = _controller.position.viewportDimension / 3.5;
      final max = _controller.position.maxScrollExtent;
      _controller.animateTo(
        (target * tabWidth).clamp(0.0, max).toDouble(),
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs;
    if (tabs.isEmpty) return const SizedBox.shrink();
    final p = widget.palette;
    final selected = _safeSelected;

    return ColoredBox(
      color: p.surface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final maxWidth = constraints.maxWidth;
          final tabWidth = tabs.length <= 3
              ? maxWidth / tabs.length
              : maxWidth / 3.5;

          final cells = [
            for (var i = 0; i < tabs.length; i++)
              CommonTabCell(
                item: tabs[i],
                selected: i == selected,
                palette: p,
                width: tabWidth,
                onClick: () => widget.onTabSelected(i),
              ),
          ];

          final row = tabs.length <= 3
              ? Row(children: cells)
              : SingleChildScrollView(
                  controller: _controller,
                  scrollDirection: Axis.horizontal,
                  child: Row(children: cells),
                );

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              row,
              Divider(
                height: 1,
                thickness: 1,
                color: p.outlineVariant.withValues(alpha: 0.5),
              ),
            ],
          );
        },
      ),
    );
  }
}
