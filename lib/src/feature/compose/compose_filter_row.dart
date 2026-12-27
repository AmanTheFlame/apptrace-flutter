import 'package:flutter/material.dart';

import '../../core/ui/theme/apptrace_theme.dart';
import 'compose_colors.dart';

class ComposeFilterRow extends StatefulWidget {
  final List<String> filters;
  final String activeFilter;
  final AppTracePalette palette;
  final int Function(String filter) filterCount;
  final ValueChanged<String> onSelectFilter;
  final String allLabel;

  const ComposeFilterRow({
    super.key,
    required this.filters,
    required this.activeFilter,
    required this.palette,
    required this.filterCount,
    required this.onSelectFilter,
    required this.allLabel,
  });

  @override
  State<ComposeFilterRow> createState() => _ComposeFilterRowState();
}

class _ComposeFilterRowState extends State<ComposeFilterRow> {
  final ScrollController _controller = ScrollController();
  final Map<String, GlobalKey> _chipKeys = {};

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(String filter) {
    widget.onSelectFilter(filter);
    final context = _chipKeys[filter]?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        alignment: 0.5,
        duration: const Duration(milliseconds: 200),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return ColoredBox(
      color: p.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 46,
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: widget.filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = widget.filters[index];
                final count = widget.filterCount(filter);
                final active = widget.activeFilter == filter;
                final color = composeStabilityColor(p, filter);
                final label = filter == 'ALL'
                    ? '${widget.allLabel} ($count)'
                    : '$filter ($count)';
                final key = _chipKeys.putIfAbsent(filter, GlobalKey.new);
                return Material(
                  key: key,
                  color: active
                      ? color.withValues(alpha: p.isDark ? 0.24 : 0.14)
                      : p.surface,
                  shape: StadiumBorder(
                    side: BorderSide(
                      width: active ? 1.3 : 1,
                      color: active ? color : p.outlineVariant,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => _select(filter),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active ? color : p.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: p.outlineVariant.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }
}
