import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/apptrace_data.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'mock_rule_editor_screen.dart';
import 'mock_strings.dart';

/// Compact inline endpoint Mock editor matching `apptrace-android`'s
/// `DetailMockTabContent` 1:1:
/// - No mocks for endpoint: toggle starts OFF; enabling reveals prefilled inline editor + Save button
/// - 1+ mocks exist for endpoint: shows top toggle + saved mocks list (all HTTP methods) + `+ New mock`
/// - Strictly one active mock per endpoint path with conflict warning bottom sheet.
class AppTraceInlineMockEditor extends ConsumerStatefulWidget {
  final NetworkLog log;
  final MockRule? existingRule;
  final List<MockRule> endpointRules;
  final AppTracePalette palette;

  const AppTraceInlineMockEditor({
    super.key,
    required this.log,
    required this.palette,
    this.existingRule,
    this.endpointRules = const [],
  });

  @override
  ConsumerState<AppTraceInlineMockEditor> createState() =>
      _AppTraceInlineMockEditorState();
}

class _AppTraceInlineMockEditorState
    extends ConsumerState<AppTraceInlineMockEditor> {
  late String _ruleId;
  late bool _enabled;
  late bool _showTree;
  late int _statusCode;
  late TextEditingController _pathController;
  late TextEditingController _delayController;
  late TextEditingController _bodyController;
  late List<(TextEditingController, TextEditingController)> _headerRows;

  MockStrings get _strings =>
      MockStrings.of(ref.read(appTraceSettingsProvider).language);

  List<MockRule> get _effectiveEndpointRules {
    if (widget.endpointRules.isNotEmpty) return widget.endpointRules;
    if (widget.existingRule != null) return [widget.existingRule!];
    final path = widget.log.path.split('?').first.trim().toLowerCase();
    return AppTraceCore.instance.mockStore.rules
        .where((r) => r.pathPattern.trim().toLowerCase() == path)
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    _initFromWidget();
  }

  @override
  void didUpdateWidget(covariant AppTraceInlineMockEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.existingRule?.id != widget.existingRule?.id ||
        oldWidget.log.id != widget.log.id) {
      _disposeControllers();
      _initFromWidget();
    }
  }

  void _initFromWidget() {
    final existing = widget.existingRule;
    final log = widget.log;
    _ruleId = existing?.id ?? 'mock_${AppTraceCore.instance.nextId()}';
    _enabled = existing?.enabled ?? false;
    _showTree = false;
    _statusCode = existing?.statusCode ?? log.statusCode ?? 200;
    _pathController = TextEditingController(
      text: existing?.pathPattern ?? log.path.split('?').first,
    );
    _delayController = TextEditingController(
      text: (existing?.delayMs ?? 0).toString(),
    );
    _bodyController = TextEditingController(
      text:
          existing?.responseBody ??
          log.formattedResponseBody ??
          '{\n  "mocked": true\n}',
    );
    _pathController.addListener(_onChanged);
    _delayController.addListener(_onChanged);
    _bodyController.addListener(_onChanged);
    _headerRows = [
      (
        TextEditingController(text: 'Content-Type'),
        TextEditingController(text: log.contentType ?? 'application/json'),
      ),
      (
        TextEditingController(text: 'X-AppTrace-Mock'),
        TextEditingController(text: 'true'),
      ),
    ];
  }

  void _onChanged() => setState(() {});

  void _disposeControllers() {
    _pathController.dispose();
    _delayController.dispose();
    _bodyController.dispose();
    for (final (k, v) in _headerRows) {
      k.dispose();
      v.dispose();
    }
  }

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  bool get _isDraftValid {
    final path = _pathController.text.trim();
    final rawDelay = _delayController.text.trim();
    final delayOk = rawDelay.isEmpty || ((int.tryParse(rawDelay) ?? -1) >= 0);
    return path.isNotEmpty &&
        _statusCode >= 100 &&
        _statusCode <= 599 &&
        delayOk;
  }

  Object? _parseJsonOrNull(String raw) {
    final trimmed = raw.trim();
    if (!(trimmed.startsWith('{') || trimmed.startsWith('['))) return null;
    try {
      return jsonDecode(trimmed);
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveInline() async {
    if (!_isDraftValid) return;
    final path = _pathController.text.trim();
    final delay = int.tryParse(_delayController.text.trim()) ?? 0;
    final headers = <String, String>{};
    for (final (k, v) in _headerRows) {
      final key = k.text.trim();
      if (key.isNotEmpty) headers[key] = v.text.trim();
    }
    final rule = MockRule(
      id: _ruleId,
      enabled: true,
      method: widget.log.method.toUpperCase(),
      pathPattern: path,
      statusCode: _statusCode,
      delayMs: delay.clamp(0, 60000),
      responseBody: _bodyController.text,
      responseHeaders: headers.isEmpty
          ? const {'content-type': 'application/json'}
          : headers,
    );
    final allRules = AppTraceCore.instance.mockStore.rules;
    final conflicts = MockRule.findConflictingActive(rule, allRules);
    if (conflicts.isNotEmpty) {
      final confirmed = await showMockConflictBottomSheet(
        context,
        targetRule: rule,
        conflictingRules: conflicts,
        palette: widget.palette,
      );
      if (confirmed != true || !mounted) return;
      for (final active in conflicts) {
        AppTraceCore.instance.mockStore.toggle(active.id);
      }
    }
    AppTraceCore.instance.mockStore.upsert(rule);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_strings.savedFor(rule.method, rule.pathPattern)),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    setState(() {});
  }

  Future<void> _toggleRule(MockRule rule, bool wantEnabled) async {
    final store = AppTraceCore.instance.mockStore;
    if (!wantEnabled) {
      store.toggle(rule.id);
      setState(() {});
      return;
    }
    final conflicts = MockRule.findConflictingActive(rule, store.rules);
    if (conflicts.isEmpty) {
      store.toggle(rule.id);
      setState(() {});
      return;
    }
    final confirmed = await showMockConflictBottomSheet(
      context,
      targetRule: rule,
      conflictingRules: conflicts,
      palette: widget.palette,
    );
    if (confirmed == true && mounted) {
      for (final active in conflicts) {
        store.toggle(active.id);
      }
      store.toggle(rule.id);
      setState(() {});
    }
  }

  Future<void> _openEditorSheet({MockRule? existing}) async {
    final log = widget.log;
    final seed = existing == null
        ? MockRule(
            id: 'mock_${AppTraceCore.instance.nextId()}',
            enabled: false,
            method: log.method.toUpperCase(),
            pathPattern: log.path.split('?').first,
            statusCode: log.statusCode ?? 200,
            responseBody: log.formattedResponseBody ?? '{\n  "mocked": true\n}',
          )
        : null;
    final saved = await openMockRuleEditor(
      context,
      palette: widget.palette,
      existingRule: existing,
      draftSeed: seed,
    );
    if (saved != null && mounted) setState(() {});
  }

  void _addHeaderRow() {
    setState(() {
      _headerRows.add((TextEditingController(), TextEditingController()));
    });
  }

  void _removeHeaderRow(int index) {
    setState(() {
      final (k, v) = _headerRows.removeAt(index);
      k.dispose();
      v.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final rules = _effectiveEndpointRules;
    final hasExisting = rules.isNotEmpty;
    final anyEnabled = rules.any((r) => r.enabled);
    final safeStatus = s.statusPresets.containsKey(_statusCode)
        ? _statusCode
        : 200;
    final parsedJson = _parseJsonOrNull(_bodyController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top enable toggle
        _card(
          p,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.mockThisEndpoint,
                      style: AppTraceTokens.titleMd(p.onSurface),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasExisting
                          ? s.endpointActiveSummary(
                              rules.where((r) => r.enabled).length,
                              rules.length,
                            )
                          : s.enableEndpointHint,
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              AppTraceSwitch(
                value: hasExisting ? anyEnabled : _enabled,
                palette: p,
                onChanged: (checked) {
                  if (hasExisting) {
                    final target = checked
                        ? rules.firstWhere(
                            (r) => !r.enabled,
                            orElse: () => rules.first,
                          )
                        : rules.firstWhere(
                            (r) => r.enabled,
                            orElse: () => rules.first,
                          );
                    _toggleRule(target, checked);
                  } else {
                    setState(() => _enabled = checked);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Existing mocks list (shows ALL methods for this endpoint)
        if (hasExisting) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                s.mocksForEndpoint(rules.length),
                style: AppTraceTokens.labelSm(p.onSurfaceVariant),
              ),
              TextButton.icon(
                onPressed: () => _openEditorSheet(),
                icon: Icon(Icons.add_rounded, size: 15, color: p.primary),
                label: Text(
                  s.newMock,
                  style: AppTraceTokens.labelXs(p.primary),
                ),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          for (final rule in rules) ...[
            _buildRuleRow(p, s, rule),
            const SizedBox(height: 6),
          ],
        ] else if (_enabled) ...[
          // Inline prefilled editor (shown only when NO mocks exist and toggle is ON)
          _card(
            p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.matchedPath, style: AppTraceTokens.labelSm(p.primary)),
                const SizedBox(height: 6),
                TextField(
                  controller: _pathController,
                  style: AppTraceTokens.monoSm(p.onSurface),
                  decoration: _inputDecoration(p, '/v1/endpoint'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.httpStatus,
                            style: AppTraceTokens.labelSm(p.primary),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: p.background,
                              borderRadius: BorderRadius.circular(
                                AppTraceTokens.radiusSm,
                              ),
                              border: Border.all(color: p.outlineVariant),
                            ),
                            child: DropdownButtonHideUnderline(
                              child: DropdownButton<int>(
                                value: safeStatus,
                                isExpanded: true,
                                dropdownColor: p.surface,
                                style: AppTraceTokens.labelSm(p.onSurface),
                                items: s.statusPresets.entries
                                    .map(
                                      (e) => DropdownMenuItem<int>(
                                        value: e.key,
                                        child: Text(e.value),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _statusCode = val);
                                  }
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.delayMsLabel,
                            style: AppTraceTokens.labelSm(p.primary),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _delayController,
                            keyboardType: TextInputType.number,
                            style: AppTraceTokens.monoSm(p.onSurface),
                            decoration: _inputDecoration(p, '0'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.inlineHeadersTitle,
                        style: AppTraceTokens.labelSm(p.primary),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _addHeaderRow,
                      icon: Icon(Icons.add, size: 15, color: p.primary),
                      label: Text(
                        s.addHeader,
                        style: AppTraceTokens.labelXs(p.primary),
                      ),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
                if (_headerRows.isEmpty)
                  CommonEmptyState(
                    icon: Icons.http_rounded,
                    title: s.noHeaders,
                    subtitle: s.inlineNoHeadersSubtitle,
                    palette: p,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  )
                else
                  for (var i = 0; i < _headerRows.length; i++) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _headerRows[i].$1,
                            style: AppTraceTokens.monoSm(p.onSurface),
                            decoration: _inputDecoration(p, s.headerKeyHint),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _headerRows[i].$2,
                            style: AppTraceTokens.monoSm(p.onSurface),
                            decoration: _inputDecoration(p, s.headerValueHint),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          iconSize: 16,
                          icon: Icon(Icons.close, color: p.onSurfaceVariant),
                          onPressed: () => _removeHeaderRow(i),
                        ),
                      ],
                    ),
                  ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            p,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.mockJsonBody,
                      style: AppTraceTokens.labelSm(p.primary),
                    ),
                    if (parsedJson != null)
                      Row(
                        children: [
                          _modeChip(
                            p,
                            label: s.treeLabel,
                            selected: _showTree,
                            left: true,
                            onTap: () => setState(() => _showTree = true),
                          ),
                          _modeChip(
                            p,
                            label: s.rawLabel,
                            selected: !_showTree,
                            left: false,
                            onTap: () => setState(() => _showTree = false),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                if (_showTree && parsedJson != null)
                  AppTracePayloadBodyCard(
                    title: s.mockBodyTitle,
                    rawBody: _bodyController.text,
                    palette: p,
                  )
                else
                  TextField(
                    controller: _bodyController,
                    maxLines: 8,
                    style: AppTraceTokens.monoSm(p.onSurface),
                    decoration: _inputDecoration(p, '{"mocked": true}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _isDraftValid ? _saveInline : null,
            icon: const Icon(Icons.check, size: 17),
            label: Text(s.saveRule),
            style: FilledButton.styleFrom(
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  AppTraceTokens.radiusDefault,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRuleRow(AppTracePalette p, MockStrings s, MockRule rule) {
    final statusColor = !rule.enabled
        ? p.onSurfaceVariant
        : rule.statusCode >= 500
        ? p.error
        : rule.statusCode >= 400
        ? p.warning
        : p.success;
    return Container(
      decoration: BoxDecoration(
        color: rule.enabled ? p.surface : p.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: rule.enabled
              ? p.primary.withValues(alpha: 0.5)
              : p.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _openEditorSheet(existing: rule),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  '${rule.statusCode}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${rule.method.toUpperCase()} ${rule.pathPattern}',
                      style: AppTraceTokens.monoSm(p.onSurface)
                          .copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      s.ruleDetail(
                        rule.delayMs,
                        AppTraceFormat.bytes(rule.responseBody.length),
                        rule.enabled ? s.rowActive : s.rowPaused,
                      ),
                      style: AppTraceTokens.bodySm(p.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              AppTraceSwitch(
                value: rule.enabled,
                palette: p,
                onChanged: (next) => _toggleRule(rule, next),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _modeChip(
    AppTracePalette p, {
    required String label,
    required bool selected,
    required bool left,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? p.primary : p.surface,
          borderRadius: BorderRadius.horizontal(
            left: left ? const Radius.circular(8) : Radius.zero,
            right: left ? Radius.zero : const Radius.circular(8),
          ),
          border: Border.all(color: selected ? p.primary : p.outlineVariant),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? p.onPrimary : p.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _card(AppTracePalette p, {required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusMd),
        border: Border.all(color: p.outlineVariant),
      ),
      child: child,
    );
  }

  InputDecoration _inputDecoration(AppTracePalette p, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTraceTokens.monoSm(p.onSurfaceVariant),
      filled: true,
      fillColor: p.background,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
        borderSide: BorderSide(color: p.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
        borderSide: BorderSide(color: p.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTraceTokens.radiusSm),
        borderSide: BorderSide(color: p.primary, width: 1.5),
      ),
    );
  }
}
