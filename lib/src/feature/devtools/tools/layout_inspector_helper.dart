import 'package:flutter/widgets.dart';

/// Snapshot of a single node in Flutter's widget/render tree.
class LayoutNodeSnapshot {
  final int depth;
  final String widgetName;
  final int widthPx;
  final int heightPx;

  const LayoutNodeSnapshot({
    required this.depth,
    required this.widgetName,
    required this.widthPx,
    required this.heightPx,
  });
}

/// Lightweight on-device Flutter widget tree snapshotter
/// (1:1 parity with Android's `LayoutInspectorHelper`).
class LayoutInspectorHelper {
  LayoutInspectorHelper._();

  static List<LayoutNodeSnapshot> captureTree(
    BuildContext? rootContext, {
    int maxNodes = 80,
  }) {
    if (rootContext == null) return const [];
    final out = <LayoutNodeSnapshot>[];

    void visit(Element element, int depth) {
      if (out.length >= maxNodes) return;
      final size = element.renderObject is RenderBox
          ? (element.renderObject! as RenderBox).hasSize
                ? (element.renderObject! as RenderBox).size
                : Size.zero
          : Size.zero;
      out.add(
        LayoutNodeSnapshot(
          depth: depth,
          widgetName: element.widget.runtimeType.toString(),
          widthPx: size.width.round(),
          heightPx: size.height.round(),
        ),
      );
      element.visitChildren((child) => visit(child, depth + 1));
    }

    if (rootContext is Element) {
      visit(rootContext, 0);
    }
    return out;
  }

  static String formatTree(List<LayoutNodeSnapshot> nodes) {
    final buf = StringBuffer();
    for (final node in nodes) {
      final indent = '  ' * (node.depth > 8 ? 8 : node.depth);
      buf.writeln(
        '$indent${node.widgetName} (${node.widthPx}x${node.heightPx}dp)',
      );
    }
    return buf.toString().trimRight();
  }
}
