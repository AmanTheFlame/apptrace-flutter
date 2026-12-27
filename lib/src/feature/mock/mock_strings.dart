/// English copy for the Mocks tab and mock editor, ported from Android's
/// `apptrace_mock_*` string resources and hard-coded Kotlin labels.
abstract final class MockStrings {
  static const String emptyTitle = 'No mock rules yet';
  static const String emptySubtitle =
      "Tap + New Rule above or create a mock from any API call's detail screen. "
      'Rules stay cached until disabled or deleted.';
  static const String newRule = 'New Rule';
  static const String saveRule = 'Save Rule';
  static const String updateRule = 'Update Rule';
  static const String editorTitleCreate = 'NEW MOCK';
  static const String editorTitleEdit = 'MOCK';
  static const String ruleTab = 'Rule';
  static const String headersTab = 'Headers';
  static const String bodyTab = 'Body';
  static const String ruleEnabled = 'Rule Enabled';
  static const String ruleEnabledHint = 'Intercept matching requests locally';
  static const String pathPatternLabel = 'Path Pattern';
  static const String pathPatternPlaceholder = '/api/v1/...';
  static const String statusCodeLabel = 'Status Code';
  static const String delayLabel = 'Latency Delay (ms)';
  static const String headersTitle = 'Mocked Response Headers';
  static const String headersSubtitle = 'Overrides or appends headers on intercept';
  static const String headersAdd = 'Add';
  static const String noHeaders = 'No Mocked Headers';
  static const String noHeadersSubtitle =
      'Tap + Add above to override or append response headers.';
  static const String headerNamePlaceholder = 'Header-Name';
  static const String headerValuePlaceholder = 'value';
  static const String headerBehavior = 'HEADER BEHAVIOR';
  static const String stripServerHeaders = 'Strip Real Server Headers';
  static const String stripServerHeadersHint =
      'Return only the mocked headers listed above';
  static const String bodyPayloadTitle = 'Mock Response Payload';
  static const String validJson = 'Valid JSON';
  static const String invalidJson = 'Invalid JSON';
  static const String formatAction = 'Format';
  static const String copyAction = 'Copy';
  static const String activeSummary = '%d active • %d rules';
  static const String ruleCount = '%d rule(s)';
  static const String endpointActiveCount = '%d/%d active';
  static const String rowActive = 'Active';
  static const String rowPaused = 'Paused';
  static const String selectedCount = '%d selected';
  static const String deleteTitle = 'Delete %d mock rule(s)?';
  static const String deleteMessage =
      'This will permanently remove the selected mock rule(s).';
  static const String delete = 'Delete';
  static const String cancel = 'Cancel';
  static const String conflictTitle = 'Only one mock can be active';
  static const String conflictSubtitle =
      'Only one mocked response can be sent per endpoint at a time.';
  static const String conflictMessage =
      'Enabling this mock will disable the currently active mock for the same endpoint:';
  static const String conflictSwitch = 'Switch mock';

  /// Replaces each `%d` in [template] with the next value of [args].
  static String format(String template, List<int> args) {
    var index = 0;
    return template.replaceAllMapped(RegExp('%d'), (_) => '${args[index++]}');
  }
}
