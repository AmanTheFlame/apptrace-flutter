import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

import 'mock_rule_draft.dart';

/// English and Bangla copy for the Mocks tab, mock editor and inline mock editor.
/// English ports Android's `apptrace_mock_*` resources; Bangla reuses
/// `values-bn/strings.xml` wording where the English matches.
class MockStrings {
  final AppTraceLanguage language;
  final String emptyTitle;
  final String emptySubtitle;
  final String newRule;
  final String saveRule;
  final String updateRule;
  final String editorTitleCreate;
  final String editorTitleEdit;
  final String ruleTab;
  final String headersTab;
  final String bodyTab;
  final String ruleEnabled;
  final String ruleEnabledHint;
  final String pathPatternLabel;
  final String pathPatternPlaceholder;
  final String statusCodeLabel;
  final String delayLabel;
  final String headersTitle;
  final String headersSubtitle;
  final String headersAdd;
  final String noHeaders;
  final String noHeadersSubtitle;
  final String headerNamePlaceholder;
  final String headerValuePlaceholder;
  final String bodyPayloadTitle;
  final String validJson;
  final String invalidJson;
  final String formatAction;
  final String copyAction;
  final String rowActive;
  final String rowPaused;
  final String deleteMessage;
  final String newMock;
  final String mockThisEndpoint;
  final String enableEndpointHint;
  final String matchedPath;
  final String httpStatus;
  final String delayMsLabel;
  final String addHeader;
  final String inlineHeadersTitle;
  final String inlineNoHeadersSubtitle;
  final String mockJsonBody;
  final String mockBodyTitle;
  final String treeLabel;
  final String rawLabel;
  final String headerKeyHint;
  final String headerValueHint;
  final String methodLabel;
  final String msUnit;
  final String removeHeader;
  final String copyBody;
  final String addRuleTooltip;
  final String pauseAllTooltip;
  final String resumeAllTooltip;
  final String composerPathHint;
  final String backTooltip;
  final String saveTooltip;
  final String deleteTooltip;
  final Map<int, String> statusPresets;

  const MockStrings._({
    required this.language,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.newRule,
    required this.saveRule,
    required this.updateRule,
    required this.editorTitleCreate,
    required this.editorTitleEdit,
    required this.ruleTab,
    required this.headersTab,
    required this.bodyTab,
    required this.ruleEnabled,
    required this.ruleEnabledHint,
    required this.pathPatternLabel,
    required this.pathPatternPlaceholder,
    required this.statusCodeLabel,
    required this.delayLabel,
    required this.headersTitle,
    required this.headersSubtitle,
    required this.headersAdd,
    required this.noHeaders,
    required this.noHeadersSubtitle,
    required this.headerNamePlaceholder,
    required this.headerValuePlaceholder,
    required this.bodyPayloadTitle,
    required this.validJson,
    required this.invalidJson,
    required this.formatAction,
    required this.copyAction,
    required this.rowActive,
    required this.rowPaused,
    required this.deleteMessage,
    required this.newMock,
    required this.mockThisEndpoint,
    required this.enableEndpointHint,
    required this.matchedPath,
    required this.httpStatus,
    required this.delayMsLabel,
    required this.addHeader,
    required this.inlineHeadersTitle,
    required this.inlineNoHeadersSubtitle,
    required this.mockJsonBody,
    required this.mockBodyTitle,
    required this.treeLabel,
    required this.rawLabel,
    required this.headerKeyHint,
    required this.headerValueHint,
    required this.methodLabel,
    required this.msUnit,
    required this.removeHeader,
    required this.copyBody,
    required this.addRuleTooltip,
    required this.pauseAllTooltip,
    required this.resumeAllTooltip,
    required this.composerPathHint,
    required this.backTooltip,
    required this.saveTooltip,
    required this.deleteTooltip,
    required this.statusPresets,
  });

  static const MockStrings english = MockStrings._(
    language: AppTraceLanguage.english,
    emptyTitle: 'No mock rules yet',
    emptySubtitle:
        "Tap + New Rule above or create a mock from any API call's detail screen. "
        'Rules stay cached until disabled or deleted.',
    newRule: 'New Rule',
    saveRule: 'Save Rule',
    updateRule: 'Update Rule',
    editorTitleCreate: 'NEW MOCK',
    editorTitleEdit: 'MOCK',
    ruleTab: 'Rule',
    headersTab: 'Headers',
    bodyTab: 'Body',
    ruleEnabled: 'Rule Enabled',
    ruleEnabledHint: 'Intercept matching requests locally',
    pathPatternLabel: 'Path Pattern',
    pathPatternPlaceholder: '/api/v1/...',
    statusCodeLabel: 'Status Code',
    delayLabel: 'Latency Delay (ms)',
    headersTitle: 'Mocked Response Headers',
    headersSubtitle: 'Overrides or appends headers on intercept',
    headersAdd: 'Add',
    noHeaders: 'No Mocked Headers',
    noHeadersSubtitle:
        'Tap + Add above to override or append response headers.',
    headerNamePlaceholder: 'Header-Name',
    headerValuePlaceholder: 'value',
    bodyPayloadTitle: 'Mock Response Payload',
    validJson: 'Valid JSON',
    invalidJson: 'Invalid JSON',
    formatAction: 'Format',
    copyAction: 'Copy',
    rowActive: 'Active',
    rowPaused: 'Paused',
    deleteMessage: 'This will permanently remove the selected mock rule(s).',
    newMock: 'New mock',
    mockThisEndpoint: 'Mock This Endpoint',
    enableEndpointHint:
        'Enable to configure a mocked response for this endpoint',
    matchedPath: 'Matched Path',
    httpStatus: 'HTTP Status',
    delayMsLabel: 'Delay (ms)',
    addHeader: 'Add header',
    inlineHeadersTitle: 'Mock Response Headers',
    inlineNoHeadersSubtitle: 'Tap + Add header above to append headers.',
    mockJsonBody: 'Mock JSON Body',
    mockBodyTitle: 'Mock Body',
    treeLabel: 'Tree',
    rawLabel: 'Raw',
    headerKeyHint: 'Header',
    headerValueHint: 'Value',
    methodLabel: 'Method',
    msUnit: 'ms',
    removeHeader: 'Remove header',
    copyBody: 'Copy body',
    addRuleTooltip: 'New rule',
    pauseAllTooltip: 'Pause all mocks',
    resumeAllTooltip: 'Resume all mocks',
    composerPathHint: 'POST /api/v1/...',
    backTooltip: 'Back to API mocks',
    saveTooltip: 'Save',
    deleteTooltip: 'Delete',
    statusPresets: {
      200: '200 OK',
      201: '201 Created',
      400: '400 Bad Request',
      401: '401 Unauthorized',
      403: '403 Forbidden',
      404: '404 Not Found',
      406: '406 Not Acceptable',
      500: '500 Server Error',
      503: '503 Unavailable',
    },
  );

  static const MockStrings bangla = MockStrings._(
    language: AppTraceLanguage.bangla,
    emptyTitle: 'কোনো মক রুল নেই',
    emptySubtitle: 'উপরে + নতুন রুল ট্যাপ করুন অথবা যেকোনো API ডিটেইল স্ক্রিন থেকে মক তৈরি করুন। ডিলিট বা বন্ধ না করা পর্যন্ত রুল সেভ থাকবে।',
    newRule: 'নতুন রুল',
    saveRule: 'রুল সেভ করুন',
    updateRule: 'রুল আপডেট করুন',
    editorTitleCreate: 'নতুন মক',
    editorTitleEdit: 'মক',
    ruleTab: 'রুল',
    headersTab: 'হেডার',
    bodyTab: 'বডি',
    ruleEnabled: 'রুল চালু',
    ruleEnabledHint: 'মিলে যাওয়া রিকোয়েস্ট লোকালি ইন্টারসেপ্ট করুন',
    pathPatternLabel: 'পাথ প্যাটার্ন',
    pathPatternPlaceholder: '/api/v1/...',
    statusCodeLabel: 'স্ট্যাটাস কোড',
    delayLabel: 'লেটেন্সি ডিলে (ms)',
    headersTitle: 'মক করা রেসপন্স হেডার',
    headersSubtitle: 'ইন্টারসেপ্টের সময় হেডার ওভাররাইড বা যোগ করে',
    headersAdd: 'যোগ করুন',
    noHeaders: 'কোনো মক হেডার নেই',
    noHeadersSubtitle:
        'রেসপন্স হেডার ওভাররাইড বা যোগ করতে উপরে + যোগ করুন ট্যাপ করুন।',
    headerNamePlaceholder: 'হেডার-নাম',
    headerValuePlaceholder: 'মান',
    bodyPayloadTitle: 'মক রেসপন্স পেলোড',
    validJson: 'বৈধ JSON',
    invalidJson: 'অবৈধ JSON',
    formatAction: 'ফরম্যাট',
    copyAction: 'কপি',
    rowActive: 'সক্রিয়',
    rowPaused: 'বিরতি',
    deleteMessage: 'নির্বাচিত মক রুল(গুলো) স্থায়ীভাবে মুছে যাবে।',
    newMock: 'নতুন মক',
    mockThisEndpoint: 'এই এন্ডপয়েন্ট মক করুন',
    enableEndpointHint:
        'এই এন্ডপয়েন্টের জন্য মক রেসপন্স কনফিগার করতে চালু করুন',
    matchedPath: 'মিলে যাওয়া পাথ',
    httpStatus: 'HTTP স্ট্যাটাস',
    delayMsLabel: 'ডিলে (ms)',
    addHeader: 'হেডার যোগ করুন',
    inlineHeadersTitle: 'মক রেসপন্স হেডার',
    inlineNoHeadersSubtitle:
        'উপরে "হেডার যোগ করুন"-এ ট্যাপ করে হেডার যোগ করুন।',
    mockJsonBody: 'মক JSON বডি',
    mockBodyTitle: 'মক বডি',
    treeLabel: 'ট্রি',
    rawLabel: 'Raw',
    headerKeyHint: 'হেডার',
    headerValueHint: 'মান',
    methodLabel: 'মেথড',
    msUnit: 'ms',
    removeHeader: 'হেডার সরান',
    copyBody: 'বডি কপি করুন',
    addRuleTooltip: 'নতুন রুল',
    pauseAllTooltip: 'সব মক বিরতি দিন',
    resumeAllTooltip: 'সব মক চালু করুন',
    composerPathHint: 'POST /api/v1/...',
    backTooltip: 'API মকে ফিরে যান',
    saveTooltip: 'সেভ করুন',
    deleteTooltip: 'ডিলিট করুন',
    statusPresets: {
      200: '200 ঠিক আছে',
      201: '201 তৈরি হয়েছে',
      400: '400 খারাপ অনুরোধ',
      401: '401 অননুমোদিত',
      403: '403 নিষিদ্ধ',
      404: '404 পাওয়া যায়নি',
      406: '406 গ্রহণযোগ্য নয়',
      500: '500 সার্ভার এরর',
      503: '503 অনুপলব্ধ',
    },
  );

  /// Returns localized strings for [language].
  static MockStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }

  bool get _isBangla => language == AppTraceLanguage.bangla;

  String formatLabel(MockBodyFormat format) => switch (format) {
    MockBodyFormat.json => 'JSON',
    MockBodyFormat.text => _isBangla ? 'টেক্সট' : 'Text',
    MockBodyFormat.xml => 'XML',
    MockBodyFormat.html => 'HTML',
    MockBodyFormat.empty => _isBangla ? 'খালি' : 'Empty',
  };

  String deleteTitle(int count) => _isBangla
      ? 'এই $count টি মক রুল ডিলিট করবেন?'
      : 'Delete $count mock rule(s)?';

  /// Android `apptrace_mock_active_summary`.
  String activeSummary(int active, int total) => _isBangla
      ? '$activeটি সক্রিয় • $totalটি রুল'
      : '$active active • $total rules';

  String ruleCount(int count) => _isBangla ? '$count টি রুল' : '$count rule(s)';

  /// Body MIME label shown in the Body tab meta row.
  String mimeType(MockBodyFormat format) => switch (format) {
    MockBodyFormat.json => 'application/json',
    MockBodyFormat.text => 'text/plain',
    MockBodyFormat.xml => 'application/xml',
    MockBodyFormat.html => 'text/html',
    MockBodyFormat.empty => '',
  };

  String headerTotal(int count) =>
      _isBangla ? '$countটি হেডার' : '$count headers';

  /// Android `apptrace_mock_active_count`.
  String endpointActiveCount(int active, int total) =>
      _isBangla ? '$active/$total সক্রিয়' : '$active/$total active';

  String endpointActiveSummary(int active, int total) => _isBangla
      ? '$activeটি সক্রিয় • এই এন্ডপয়েন্টে $totalটি মক'
      : '$active active • $total mock(s) for this endpoint';

  String mocksForEndpoint(int count) => _isBangla
      ? 'এই এন্ডপয়েন্টের মক ($count)'
      : 'Mocks for this endpoint ($count)';

  /// Android `apptrace_message_mock_rule_saved`, with the endpoint appended.
  String savedFor(String method, String path) => _isBangla
      ? '$method $path এর জন্য মক রুল সেভ হয়েছে'
      : 'Mock rule saved for $method $path';

  /// Android `apptrace_mock_delay_label` followed by the payload size and state.
  String ruleDetail(int delayMs, String size, String state) => _isBangla
      ? 'ডিলে $delayMs ms • $size • $state'
      : 'Delay $delayMs ms • $size • $state';
}
