import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';

/// Interactive collapsible JSON tree card matching `apptrace-android`'s
/// `CommonJsonTreeView`.
///
/// Automatically falls back to highlighted monospace text when [rawBody] is not
/// valid JSON.
class AppTracePayloadBodyCard extends StatefulWidget {
  final String title;
  final String? rawBody;
  final String searchQuery;
  final AppTracePalette palette;
  final AppTraceStrings? strings;

  const AppTracePayloadBodyCard({
    super.key,
    required this.title,
    required this.rawBody,
    required this.palette,
    this.searchQuery = '',
    this.strings,
  });

  @override
  State<AppTracePayloadBodyCard> createState() =>
      _AppTracePayloadBodyCardState();
}

class _AppTracePayloadBodyCardState extends State<AppTracePayloadBodyCard> {
  static const int _nodeLimit = 50;
  static const int _autoCollapseSize = 20;

  /// User overrides keyed by node path. Absent entries use the default rule.
  final Map<String, bool> _collapsedOverrides = <String, bool>{};
  Object? _parsedJson;
  String? _prettyJson;
  List<String> _containerPaths = const [];

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(covariant AppTracePayloadBodyCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rawBody != widget.rawBody) {
      _collapsedOverrides.clear();
      _parse();
    }
  }

  void _parse() {
    final raw = widget.rawBody?.trim();
    _parsedJson = null;
    _prettyJson = null;
    _containerPaths = const [];
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map || decoded is List) {
        _parsedJson = decoded;
        _prettyJson = const JsonEncoder.withIndent('  ').convert(decoded);
        final paths = <String>[];
        _collectPaths(decoded, r'$', paths);
        _containerPaths = paths;
      }
    } catch (_) {
      _parsedJson = null;
      _prettyJson = null;
      _containerPaths = const [];
    }
  }

  void _collectPaths(Object? node, String path, List<String> out) {
    if (node is Map && node.isNotEmpty) {
      out.add(path);
      node.forEach((k, v) => _collectPaths(v, '$path.$k', out));
    } else if (node is List && node.isNotEmpty) {
      out.add(path);
      for (var i = 0; i < node.length; i++) {
        _collectPaths(node[i], '$path[$i]', out);
      }
    }
  }

  /// Mirrors Android: containers larger than 20 entries, or non-empty
  /// containers nested at depth 2 or deeper, start collapsed.
  bool _isCollapsed(String path, int depth, int size) {
    final override = _collapsedOverrides[path];
    if (override != null) return override;
    return size > _autoCollapseSize || (depth >= 2 && size > 0);
  }

  void _toggle(String path, int depth, int size) {
    setState(() {
      _collapsedOverrides[path] = !_isCollapsed(path, depth, size);
    });
  }

  int _countMatches(String text, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return 0;
    final hay = text.toLowerCase();
    var count = 0;
    var index = 0;
    while ((index = hay.indexOf(q, index)) != -1) {
      count++;
      index += q.length;
    }
    return count;
  }

  void _toggleAll() {
    final anyCollapsed = _collapsedOverrides.values.any((v) => v);
    setState(() {
      _collapsedOverrides.clear();
      if (!anyCollapsed) {
        for (final path in _containerPaths) {
          if (path != r'$') _collapsedOverrides[path] = true;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings ?? AppTraceStrings.english;
    final raw = widget.rawBody;
    final displayText = (raw == null || raw.trim().isEmpty)
        ? '[No body]'
        : (_prettyJson ?? raw);
    final query = widget.searchQuery.trim();
    final matchCount = _countMatches(displayText, query);
    final cardTitle = query.isNotEmpty
        ? '${widget.title} · $matchCount match${matchCount == 1 ? '' : 'es'}'
        : widget.title;
    final hasCollapsible = _parsedJson != null && _containerPaths.length > 1;
    final anyCollapsed = _collapsedOverrides.values.any((v) => v);

    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(color: p.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    cardTitle,
                    style: AppTraceTokens.labelMd(p.primary),
                  ),
                ),
                if (hasCollapsible)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 18,
                    tooltip: anyCollapsed ? s.jsonExpandAll : s.jsonCollapseAll,
                    icon: Icon(
                      anyCollapsed
                          ? Icons.unfold_more_rounded
                          : Icons.unfold_less_rounded,
                      color: p.onSurfaceVariant,
                    ),
                    onPressed: _toggleAll,
                  ),
                if (raw != null && raw.trim().isNotEmpty)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    iconSize: 17,
                    tooltip: widget.title,
                    icon: Icon(Icons.copy, color: p.primary),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: displayText));
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(s.copiedToClipboard(widget.title)),
                            duration: const Duration(seconds: 2),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                    },
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: p.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
                border: Border.all(
                  color: p.outlineVariant.withValues(alpha: 0.6),
                ),
              ),
              child: _parsedJson != null
                  ? SelectionArea(
                      child: _buildNode(
                        p: p,
                        keyName: null,
                        value: _parsedJson,
                        path: r'$',
                        depth: 0,
                      ),
                    )
                  : SelectableText.rich(
                      _highlightedSpan(displayText, p.onSurface, query, p),
                      style: AppTraceTokens.monoSm(p.onSurface),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNode({
    required AppTracePalette p,
    required String? keyName,
    required Object? value,
    required String path,
    required int depth,
  }) {
    final indent = depth * 14.0;
    final query = widget.searchQuery.trim();

    if (value is Map || value is List) {
      final isMap = value is Map;
      final List<MapEntry<String?, Object?>> entries = switch (value) {
        final Map<Object?, Object?> m => m.entries
            .map((e) => MapEntry<String?, Object?>(e.key.toString(), e.value))
            .toList(growable: false),
        final List<Object?> l => [
          for (final item in l) MapEntry<String?, Object?>(null, item),
        ],
        _ => const <MapEntry<String?, Object?>>[],
      };
      final size = entries.length;
      final open = isMap ? '{' : '[';
      final close = isMap ? '}' : ']';
      final isCollapsed = _isCollapsed(path, depth, size);
      final summary = isMap ? '$size keys' : '$size items';
      final collapsedText = isMap ? '{ $summary }' : '[ $summary ]';
      final headerStyle = AppTraceTokens.monoSm(p.onSurface);
      final keyPrefix = keyName == null
          ? null
          : _highlightedSpan('"$keyName"', p.primary, query, p, bold: true);

      final children = <Widget>[];
      if (!isCollapsed) {
        final shown = size > _nodeLimit
            ? entries.sublist(0, _nodeLimit)
            : entries;
        for (var i = 0; i < shown.length; i++) {
          final entry = shown[i];
          final childPath = isMap ? '$path.${entry.key}' : '$path[$i]';
          children.add(
            _buildNode(
              p: p,
              keyName: entry.key,
              value: entry.value,
              path: childPath,
              depth: depth + 1,
            ),
          );
        }
        if (size > _nodeLimit) {
          final more = size - _nodeLimit;
          children.add(
            Padding(
              padding: EdgeInsets.only(left: indent + 14),
              child: Text(
                isMap ? '… ($more more keys)' : '… ($more more items)',
                style: AppTraceTokens.monoSm(p.onSurfaceVariant)
                    .copyWith(fontSize: 11),
              ),
            ),
          );
        }
        children.add(
          Padding(
            padding: EdgeInsets.only(left: indent),
            child: Text(
              close,
              style: AppTraceTokens.monoMd(p.onSurfaceVariant),
            ),
          ),
        );
      }

      final headerText = TextSpan(
        style: headerStyle,
        children: [
          if (keyPrefix != null) ...[
            keyPrefix,
            const TextSpan(text: ': '),
          ],
          TextSpan(text: isCollapsed ? collapsedText : open),
        ],
      );

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _toggle(path, depth, size),
            child: Padding(
              padding: EdgeInsets.only(left: indent),
              child: Text.rich(headerText),
            ),
          ),
          ...children,
        ],
      );
    }

    final (formatted, color) = switch (value) {
      null => ('null', p.onSurfaceVariant),
      bool() => (value.toString(), p.info),
      num() => (value.toString(), p.warning),
      String() => (jsonEncode(value), p.success),
      _ => (value.toString(), p.onSurface),
    };

    return Padding(
      padding: EdgeInsets.only(left: indent),
      child: Text.rich(
        TextSpan(
          style: AppTraceTokens.monoMd(p.onSurfaceVariant),
          children: [
            if (keyName != null) ...[
              _highlightedSpan('"$keyName"', p.primary, query, p, bold: true),
              const TextSpan(text: ': '),
            ],
            _highlightedSpan(formatted, color, query, p),
          ],
        ),
      ),
    );
  }

  TextSpan _highlightedSpan(
    String text,
    Color baseColor,
    String query,
    AppTracePalette p, {
    bool bold = false,
  }) {
    final baseStyle = TextStyle(
      color: baseColor,
      fontWeight: bold ? FontWeight.w600 : FontWeight.w500,
    );
    if (query.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }
    final lower = text.toLowerCase();
    final qLower = query.toLowerCase();
    final spans = <TextSpan>[];
    var start = 0;
    while (true) {
      final idx = lower.indexOf(qLower, start);
      if (idx == -1) {
        if (start < text.length) {
          spans.add(TextSpan(text: text.substring(start), style: baseStyle));
        }
        break;
      }
      if (idx > start) {
        spans.add(TextSpan(text: text.substring(start, idx), style: baseStyle));
      }
      spans.add(
        TextSpan(
          text: text.substring(idx, idx + query.length),
          style: baseStyle.copyWith(
            backgroundColor: p.warningSoft,
            color: p.warning,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
      start = idx + query.length;
    }
    return TextSpan(children: spans);
  }
}
