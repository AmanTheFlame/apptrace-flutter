import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/lifecycle/lifecycle_style.dart';
import 'package:flutter/material.dart';

/// Horizontal pill row that filters lifecycle events by event name.
class LifecycleFilterRow extends StatefulWidget {
  const LifecycleFilterRow({
    super.key,
    required this.events,
    required this.activeEvent,
    required this.listController,
    required this.palette,
    required this.eventCount,
    required this.allLabel,
    required this.onSelectEvent,
  });

  final List<String> events;
  final String activeEvent;
  final ScrollController listController;
  final AppTracePalette palette;
  final int Function(String event) eventCount;
  final String allLabel;
  final ValueChanged<String> onSelectEvent;

  @override
  State<LifecycleFilterRow> createState() => _LifecycleFilterRowState();
}

class _LifecycleFilterRowState extends State<LifecycleFilterRow> {
  final Map<String, GlobalKey> _chipKeys = {};

  GlobalKey _keyFor(String event) =>
      _chipKeys.putIfAbsent(event, () => GlobalKey());

  void _select(String event) {
    widget.onSelectEvent(event);
    final chipContext = _keyFor(event).currentContext;
    if (chipContext != null) {
      Scrollable.ensureVisible(
        chipContext,
        alignment: 0.5,
        duration: AppTraceTokens.stateChange,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.palette;
    return ColoredBox(
      color: palette.surface,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SingleChildScrollView(
            controller: widget.listController,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                for (var i = 0; i < widget.events.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _chip(widget.events[i]),
                ],
              ],
            ),
          ),
          Divider(
            height: 1,
            thickness: 1,
            color: palette.outlineVariant.withValues(alpha: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _chip(String event) {
    final palette = widget.palette;
    final count = widget.eventCount(event);
    final active = widget.activeEvent == event;
    final color = lifecycleFilterAccent(palette, event);
    final label = event == 'ALL'
        ? '${widget.allLabel} ($count)'
        : '$event ($count)';

    return KeyedSubtree(
      key: _keyFor(event),
      child: Material(
        color: active
            ? color.withValues(alpha: palette.isDark ? 0.24 : 0.14)
            : palette.surface,
        shape: StadiumBorder(
          side: BorderSide(
            width: active ? 1.3 : 1,
            color: active ? color : palette.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _select(event),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? color : palette.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
