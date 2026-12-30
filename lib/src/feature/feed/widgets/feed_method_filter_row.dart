import 'package:flutter/material.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/feature/feed/widgets/feed_chip.dart';

/// HTTP method filter chips shown on the HTTP feed page.
class FeedMethodFilterRow extends StatefulWidget {
  final AppTracePalette palette;
  final List<String> methods;
  final Map<String, int> counts;
  final String activeMethod;
  final ValueChanged<String> onSelect;

  const FeedMethodFilterRow({
    super.key,
    required this.palette,
    required this.methods,
    required this.counts,
    required this.activeMethod,
    required this.onSelect,
  });

  @override
  State<FeedMethodFilterRow> createState() => _FeedMethodFilterRowState();
}

class _FeedMethodFilterRowState extends State<FeedMethodFilterRow> {
  final Map<String, GlobalKey> _chipKeys = <String, GlobalKey>{};

  GlobalKey _keyFor(String method) {
    return _chipKeys.putIfAbsent(method, () => GlobalKey());
  }

  @override
  void initState() {
    super.initState();
    _scrollToMethod(widget.activeMethod);
  }

  @override
  void didUpdateWidget(covariant FeedMethodFilterRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeMethod != widget.activeMethod) {
      _scrollToMethod(widget.activeMethod);
    }
  }

  void _scrollToMethod(String method) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _keyFor(method).currentContext;
      if (context == null || !mounted) return;
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        alignment: 0.5,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < widget.methods.length; i++) ...[
            FeedChip(
              key: _keyFor(widget.methods[i]),
              palette: widget.palette,
              label:
                  '${widget.methods[i]} (${widget.counts[widget.methods[i]] ?? 0})',
              selected: widget.activeMethod == widget.methods[i],
              onTap: () {
                final method = widget.methods[i];
                widget.onSelect(method);
                _scrollToMethod(method);
              },
            ),
            if (i < widget.methods.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
