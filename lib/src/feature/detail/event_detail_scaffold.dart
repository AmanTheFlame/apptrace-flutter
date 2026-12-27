import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/detail/event_detail_tab_bar.dart';

/// Frame for crash, ANR, and event details: a contextual header (back, title,
/// copy and share actions) with the tab strip docked beneath it.
class EventDetailScaffold extends StatelessWidget {
  final AppTracePalette palette;
  final String title;
  final String backTooltip;
  final VoidCallback onBack;
  final String copyTooltip;
  final VoidCallback? onCopy;
  final String shareTooltip;
  final VoidCallback onShare;
  final List<String> tabLabels;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final Widget child;

  const EventDetailScaffold({
    super.key,
    required this.palette,
    required this.title,
    required this.backTooltip,
    required this.onBack,
    required this.copyTooltip,
    required this.onCopy,
    required this.shareTooltip,
    required this.onShare,
    required this.tabLabels,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final headerBg = p.isDark ? p.surface : p.primary;
    final fg = p.isDark ? p.onSurface : p.onPrimary;

    return Scaffold(
      backgroundColor: p.surface,
      body: Column(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: headerBg,
              border: Border(bottom: BorderSide(color: p.outlineVariant)),
            ),
            child: SafeArea(
              bottom: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTraceTokens.gutterSm,
                      vertical: AppTraceTokens.gutterMd,
                    ),
                    child: Row(
                      children: [
                        _HeaderIconButton(
                          icon: Icons.arrow_back,
                          tooltip: backTooltip,
                          color: fg,
                          onPressed: onBack,
                        ),
                        const SizedBox(width: AppTraceTokens.gutterSm),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTraceTokens.titleMd(
                              fg,
                            ).copyWith(height: 1.375),
                          ),
                        ),
                        const SizedBox(width: AppTraceTokens.gutterSm),
                        _HeaderIconButton(
                          icon: Icons.content_copy,
                          tooltip: copyTooltip,
                          color: fg,
                          onPressed: onCopy,
                        ),
                        const SizedBox(width: AppTraceTokens.gutterXs),
                        _HeaderIconButton(
                          icon: Icons.share,
                          tooltip: shareTooltip,
                          color: fg,
                          onPressed: onShare,
                        ),
                      ],
                    ),
                  ),
                  EventDetailTabBar(
                    labels: tabLabels,
                    selectedIndex: selectedIndex,
                    palette: p,
                    onSelected: onTabSelected,
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback? onPressed;

  const _HeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      padding: const EdgeInsets.all(AppTraceTokens.gutterSm),
      constraints: const BoxConstraints(),
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 20, color: color),
    );
  }
}
