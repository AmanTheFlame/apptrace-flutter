import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_rule_draft.dart';

/// Editor state for one mock rule. The argument is the rule being edited, or null for a new mock.
class MockRuleEditorNotifier extends AutoDisposeFamilyNotifier<MockRuleDraft, MockRule?> {
  int _nextHeaderId = 0;

  @override
  MockRuleDraft build(MockRule? arg) {
    final draft = MockRuleDraft.from(arg);
    _nextHeaderId = draft.headers.length;
    return draft;
  }

  void setEnabled(bool enabled) => state = state.copyWith(enabled: enabled);

  void setMethod(String method) => state = state.copyWith(method: method);

  void setPath(String path) => state = state.copyWith(pathPattern: path);

  void setStatus(String status) => state = state.copyWith(status: status);

  void setDelay(String delay) => state = state.copyWith(delay: delay);

  void setFormat(MockBodyFormat format) => state = state.withFormat(format);

  void setBody(String body) => state = state.copyWith(body: body);

  void addHeader() {
    state = state.copyWith(
      headers: [
        ...state.headers,
        MockHeaderDraft(id: _nextHeaderId++, key: '', value: ''),
      ],
    );
  }

  void updateHeader(int id, {String? key, String? value}) {
    state = state.copyWith(
      headers: [
        for (final header in state.headers)
          if (header.id == id) header.copyWith(key: key, value: value) else header,
      ],
    );
  }

  void removeHeader(int id) {
    state = state.copyWith(
      headers: [
        for (final header in state.headers)
          if (header.id != id) header,
      ],
    );
  }
}

final mockRuleEditorProvider = NotifierProvider.autoDispose
    .family<MockRuleEditorNotifier, MockRuleDraft, MockRule?>(
  MockRuleEditorNotifier.new,
);
