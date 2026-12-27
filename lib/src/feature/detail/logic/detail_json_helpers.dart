import 'dart:convert';

const int kMaxContainerPaths = 500;
const int kMaxSearchMatches = 2000;

/// A search hit inside a text block. [active] marks the currently focused match.
class SearchHighlightRange {
  final int start;
  final int end;
  final bool active;

  const SearchHighlightRange({
    required this.start,
    required this.end,
    required this.active,
  });
}

/// Decodes [raw] only when it looks like a JSON object or array.
Object? parseJsonIfValid(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (!(trimmed.startsWith('{') || trimmed.startsWith('['))) return null;
  try {
    return jsonDecode(trimmed);
  } on FormatException {
    return null;
  }
}

/// Case-insensitive offsets of [query] in [text]. Falls back to a compact
/// `key:value` form when the spaced query has no direct hit.
List<int> findAllMatchOffsets(
  String text,
  String query, {
  int maxMatches = kMaxSearchMatches,
}) {
  final clean = query.trim();
  if (clean.isEmpty || text.isEmpty) return const <int>[];
  final direct = _indexesOf(text, clean, maxMatches);
  if (direct.isNotEmpty) return direct;
  final compact = clean.replaceAll(RegExp(r'\s*:\s*'), ':');
  if (compact == clean) return direct;
  return _indexesOf(text, compact, maxMatches);
}

List<int> _indexesOf(String text, String needle, int maxMatches) {
  final haystack = text.toLowerCase();
  final lowerNeedle = needle.toLowerCase();
  final out = <int>[];
  var idx = haystack.indexOf(lowerNeedle);
  while (idx >= 0 && out.length < maxMatches) {
    out.add(idx);
    idx = haystack.indexOf(lowerNeedle, idx + lowerNeedle.length);
  }
  return out;
}

/// Appends JSON container paths (objects and arrays with children) to [out].
void collectContainerPaths(
  Object? element,
  String path,
  List<String> out, {
  int maxPaths = kMaxContainerPaths,
}) {
  if (out.length >= maxPaths) return;
  if (element is Map && element.isNotEmpty) {
    out.add(path);
    for (final entry in element.entries) {
      if (out.length >= maxPaths) return;
      collectContainerPaths(
        entry.value,
        '$path.${entry.key}',
        out,
        maxPaths: maxPaths,
      );
    }
  } else if (element is List && element.isNotEmpty) {
    out.add(path);
    for (var i = 0; i < element.length; i++) {
      if (out.length >= maxPaths) return;
      collectContainerPaths(element[i], '$path[$i]', out, maxPaths: maxPaths);
    }
  }
}

/// Every case-insensitive occurrence of [query] in [text], flagged active when
/// its index equals [activeMatchIndex].
List<SearchHighlightRange> findSearchHighlights(
  String text,
  String query, {
  int activeMatchIndex = -1,
}) {
  final offsets = findAllMatchOffsets(text, query);
  final length = query.trim().length;
  return [
    for (var i = 0; i < offsets.length; i++)
      SearchHighlightRange(
        start: offsets[i],
        end: offsets[i] + length,
        active: i == activeMatchIndex,
      ),
  ];
}
