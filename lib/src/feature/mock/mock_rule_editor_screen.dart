import 'package:apptrace_flutter/src/core/ui/apptrace_core_ui.dart';
import 'package:apptrace_flutter/src/data/di/apptrace_providers.dart';
import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_conflict_flow.dart';
import 'mock_editor_header.dart';
import 'mock_editor_tab_strip.dart';
import 'mock_rule_body_tab.dart';
import 'mock_rule_editor_notifier.dart';
import 'mock_rule_headers_tab.dart';
import 'mock_rule_rule_tab.dart';
import 'mock_strings.dart';

/// Opens the full-screen mock editor. Resolves to the saved rule, or null when
/// the editor is closed without saving.
Future<MockRule?> openMockRuleEditor(
  BuildContext context, {
  required AppTracePalette palette,
  MockRule? existingRule,
  MockRule? draftSeed,
}) {
  return Navigator.of(context).push<MockRule>(
    MaterialPageRoute(
      builder: (_) => MockRuleEditorScreen(
        palette: palette,
        existingRule: existingRule,
        draftSeed: draftSeed,
      ),
    ),
  );
}

/// Full-screen mock rule editor with Rule, Headers and Body tabs.
class MockRuleEditorScreen extends ConsumerStatefulWidget {
  final AppTracePalette palette;
  final MockRule? existingRule;
  final MockRule? draftSeed;

  const MockRuleEditorScreen({
    super.key,
    required this.palette,
    required this.existingRule,
    this.draftSeed,
  });

  @override
  ConsumerState<MockRuleEditorScreen> createState() =>
      _MockRuleEditorScreenState();
}

class _MockRuleEditorScreenState extends ConsumerState<MockRuleEditorScreen> {
  final PageController _pageController = PageController();
  int _tabIndex = 0;

  MockStrings get _strings =>
      MockStrings.of(ref.read(appTraceSettingsProvider).language);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    setState(() => _tabIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  MockRule? get _seed => widget.existingRule ?? widget.draftSeed;

  Future<void> _save() async {
    final rule = ref.read(mockRuleEditorProvider(_seed)).toRule();
    final controller = ref.read(mockRulesControllerProvider);
    final allRules = ref.read(mockRulesProvider).value ?? const <MockRule>[];
    if (rule.enabled) {
      final proceed = await confirmMockActivation(
        context,
        target: rule,
        allRules: allRules,
        palette: widget.palette,
        disableRule: controller.upsert,
      );
      if (!proceed || !mounted) return;
    }
    controller.upsert(rule);
    Navigator.of(context).pop(rule);
  }

  Future<void> _deleteOrDiscard() async {
    final existing = widget.existingRule;
    if (existing == null) {
      Navigator.of(context).pop();
      return;
    }
    final confirmed = await showDeleteConfirmBottomSheet(
      context,
      title: _strings.deleteTitle(1),
      message: _strings.deleteMessage,
      palette: widget.palette,
    );
    if (confirmed != true || !mounted) return;
    ref.read(mockRulesControllerProvider).remove(existing.id);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    final s = MockStrings.of(ref.watch(appTraceSettingsProvider).language);
    final existing = widget.existingRule;
    final draft = ref.watch(mockRuleEditorProvider(_seed));
    final title = existing == null
        ? '${s.editorTitleCreate} • ${draft.method}'
        : '${s.editorTitleEdit} • ${draft.method} ${existing.pathPattern}';

    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            MockEditorHeader(
              title: title,
              palette: p,
              canSave: draft.isValid,
              backTooltip: s.backTooltip,
              saveTooltip: existing == null ? s.saveRule : s.updateRule,
              deleteTooltip: s.deleteTooltip,
              onBack: () => Navigator.of(context).pop(),
              onSave: _save,
              onDelete: _deleteOrDiscard,
            ),
            MockEditorTabStrip(
              labels: [s.ruleTab, s.headersTab, s.bodyTab],
              selectedIndex: _tabIndex,
              palette: p,
              onSelected: _selectTab,
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _tabIndex = index),
                children: [
                  MockRuleRuleTab(palette: p, seed: _seed),
                  MockRuleHeadersTab(palette: p, seed: _seed),
                  MockRuleBodyTab(palette: p, seed: _seed),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
