import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Type-safe **English** / **Bangla** strings for inspector overlay and hub
/// widgets that are not covered by `AppTraceStrings`.
class InspectorStrings {
  final AppTraceLanguage language;
  final String inspect;
  final String noTraffic;
  final String statusError;
  final String statusPending;
  final String mockedTag;
  final String request;
  final String response;
  final String noRequestBody;
  final String noResponseBody;
  final String copy;
  final String copied;
  final String fullDetails;
  final String curlTab;

  const InspectorStrings._({
    required this.language,
    required this.inspect,
    required this.noTraffic,
    required this.statusError,
    required this.statusPending,
    required this.mockedTag,
    required this.request,
    required this.response,
    required this.noRequestBody,
    required this.noResponseBody,
    required this.copy,
    required this.copied,
    required this.fullDetails,
    required this.curlTab,
  });

  static const InspectorStrings english = InspectorStrings._(
    language: AppTraceLanguage.english,
    inspect: 'Inspect',
    noTraffic: 'No traffic or events captured yet.',
    statusError: 'ERR',
    statusPending: 'PENDING',
    mockedTag: 'MOCKED',
    request: 'Request',
    response: 'Response',
    noRequestBody: '[No request body]',
    noResponseBody: '[No response body]',
    copy: 'Copy',
    copied: 'Copied!',
    fullDetails: 'Full Details',
    curlTab: 'cURL',
  );

  static const InspectorStrings bangla = InspectorStrings._(
    language: AppTraceLanguage.bangla,
    inspect: 'পরিদর্শন',
    noTraffic: 'এখনো কোনো ট্র্যাফিক বা ইভেন্ট রেকর্ড হয়নি।',
    statusError: 'ত্রুটি',
    statusPending: 'অপেক্ষমাণ',
    mockedTag: 'মক করা',
    request: 'রিকোয়েস্ট',
    response: 'রেসপন্স',
    noRequestBody: '[কোনো রিকোয়েস্ট বডি নেই]',
    noResponseBody: '[কোনো রেসপন্স বডি নেই]',
    copy: 'কপি',
    copied: 'কপি হয়েছে!',
    fullDetails: 'সম্পূর্ণ বিস্তারিত',
    curlTab: 'cURL',
  );

  String alertCount(int count) => _isBangla
      ? '$count টি অ্যালার্ট'
      : (count == 1 ? '1 alert' : '$count alerts');

  String headersAndSize({required int headers, required String size}) =>
      _isBangla
      ? 'হেডার: $headers · সাইজ: $size'
      : 'Headers: $headers · Size: $size';

  String statusLine({
    required String status,
    required String size,
    required bool mocked,
  }) {
    final mockSuffix = mocked ? ' · $mockedTag' : '';
    return _isBangla
        ? 'স্ট্যাটাস: $status · সাইজ: $size$mockSuffix'
        : 'Status: $status · Size: $size$mockSuffix';
  }

  String blockedMs(int ms) => _isBangla ? 'ব্লকড: $ms ms' : 'Blocked: $ms ms';

  bool get _isBangla => language == AppTraceLanguage.bangla;

  static InspectorStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }
}
