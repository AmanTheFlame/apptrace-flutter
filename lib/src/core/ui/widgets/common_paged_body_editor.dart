import 'dart:async';

import 'package:flutter/material.dart';

import '../../common/l10n/apptrace_strings.dart';
import '../theme/apptrace_theme.dart';
import 'apptrace_components.dart';
import 'common_json_shimmer.dart';

const int _largeBodyThreshold = 50000;
const int _bodyChunkStep = 40000;
const int _virtualChunkChars = 1000;

/// Editable body card that stays responsive for multi-MB payloads.
///
/// Small bodies (≤ 50,000 chars) use one multiline field. Large bodies are
/// revealed in 40,000-char steps every 120ms and split into 1,000-char
/// virtual chunks; tapping a loaded chunk edits it inline. Mirrors Android
/// `CommonPagedBodyEditor`.
class CommonPagedBodyEditor extends StatefulWidget {
  final String value;
  final ValueChanged<String> onValueChange;
  final AppTracePalette palette;
  final AppTraceStrings? strings;

  const CommonPagedBodyEditor({
    super.key,
    required this.value,
    required this.onValueChange,
    required this.palette,
    this.strings,
  });

  @override
  State<CommonPagedBodyEditor> createState() => _CommonPagedBodyEditorState();
}

class _CommonPagedBodyEditorState extends State<CommonPagedBodyEditor> {
  late int _visibleChars;
  late int _lastObservedLargeLen;
  int _editingChunkIndex = -1;
  int _editingChunkLength = 0;
  Timer? _revealTimer;
  late final TextEditingController _smallController;
  final TextEditingController _chunkController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final len = widget.value.length;
    final isLarge = len > _largeBodyThreshold;
    _visibleChars = isLarge ? _bodyChunkStep : len;
    _lastObservedLargeLen = isLarge ? len : 0;
    _smallController = TextEditingController(text: widget.value);
    _scheduleReveal();
  }

  @override
  void didUpdateWidget(covariant CommonPagedBodyEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    final len = widget.value.length;
    if (len > _largeBodyThreshold) {
      if ((len - _lastObservedLargeLen).abs() > 1000) {
        _lastObservedLargeLen = len;
        _visibleChars = _bodyChunkStep;
        _editingChunkIndex = -1;
        _scheduleReveal();
      }
    } else {
      _lastObservedLargeLen = 0;
      _visibleChars = len;
      _editingChunkIndex = -1;
      if (_smallController.text != widget.value) {
        _smallController.text = widget.value;
      }
    }
  }

  @override
  void dispose() {
    _revealTimer?.cancel();
    _smallController.dispose();
    _chunkController.dispose();
    super.dispose();
  }

  bool get _isLarge => widget.value.length > _largeBodyThreshold;

  bool get _isFetching => _isLarge && _visibleChars < widget.value.length;

  void _scheduleReveal() {
    _revealTimer?.cancel();
    if (!_isLarge || _visibleChars >= widget.value.length) return;
    _revealTimer = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() {
        _visibleChars = (_visibleChars + _bodyChunkStep)
            .clamp(0, widget.value.length);
      });
      _scheduleReveal();
    });
  }

  void _startEditing(int index, String chunk) {
    _chunkController.value = TextEditingValue(
      text: chunk,
      selection: TextSelection.collapsed(offset: chunk.length),
    );
    _editingChunkLength = chunk.length;
    setState(() => _editingChunkIndex = index);
  }

  void _onChunkChanged(int startOffset, String updated) {
    final full = widget.value;
    final endOffset = (startOffset + _editingChunkLength).clamp(0, full.length);
    _editingChunkLength = updated.length;
    widget.onValueChange(
      full.substring(0, startOffset) + updated + full.substring(endOffset),
    );
  }

  TextStyle _bodyStyle(Color color) =>
      AppTraceTokens.monoMd(color).copyWith(fontWeight: FontWeight.w400);

  static const _borderless = InputDecoration(
    border: InputBorder.none,
    isCollapsed: true,
    contentPadding: EdgeInsets.zero,
  );

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = widget.strings ?? AppTraceStrings.english;
    final total = widget.value.length;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
        border: Border.all(color: p.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusDefault),
        child: Column(
          children: [
            Expanded(
              child: _isLarge ? _buildLarge(p) : _buildSmall(p),
            ),
            if (_isFetching)
              ColoredBox(
                color: p.surface,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LinearProgressIndicator(
                      value: (_visibleChars / total).clamp(0.0, 1.0),
                      minHeight: 2,
                      color: p.primary,
                      backgroundColor: p.outlineVariant.withValues(alpha: 0.35),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          s.fetchingProgress(
                            AppTraceFormat.bytes(_visibleChars),
                            AppTraceFormat.bytes(total),
                          ),
                          style: AppTraceTokens.labelMd(p.onSurfaceVariant)
                              .copyWith(fontSize: 12, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmall(AppTracePalette p) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: _smallController,
        onChanged: widget.onValueChange,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        cursorColor: p.primary,
        style: _bodyStyle(p.onSurface),
        decoration: _borderless,
      ),
    );
  }

  Widget _buildLarge(AppTracePalette p) {
    final visibleEnd = _visibleChars.clamp(0, widget.value.length);
    final chunkCount = (visibleEnd + _virtualChunkChars - 1) ~/ _virtualChunkChars;
    if (chunkCount == 0) {
      return Padding(
        padding: const EdgeInsets.all(12),
        child: CommonJsonShimmer(palette: p),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: chunkCount + (_isFetching ? 1 : 0),
      itemBuilder: (context, idx) {
        if (idx == chunkCount) {
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: CommonJsonShimmer(palette: p),
          );
        }
        final start = idx * _virtualChunkChars;
        final end = (start + _virtualChunkChars).clamp(0, visibleEnd);
        if (_editingChunkIndex == idx && !_isFetching) {
          return ColoredBox(
            color: p.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: TextField(
                controller: _chunkController,
                maxLines: null,
                cursorColor: p.primary,
                style: _bodyStyle(p.onSurface),
                decoration: _borderless,
                onChanged: (updated) => _onChunkChanged(start, updated),
              ),
            ),
          );
        }
        final chunk = widget.value.substring(start, end);
        return InkWell(
          onTap: _isFetching ? null : () => _startEditing(idx, chunk),
          child: SizedBox(
            width: double.infinity,
            child: Text(
              chunk,
              style: _bodyStyle(_isFetching ? p.onSurfaceVariant : p.onSurface),
            ),
          ),
        );
      },
    );
  }
}
