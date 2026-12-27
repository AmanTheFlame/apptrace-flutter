import 'package:apptrace_flutter/src/domain/apptrace_domain.dart';

/// Localized copy for the detail feature (network and event detail screens, replay sheet).
class DetailStrings {
  final AppTraceLanguage language;

  // Tabs
  final String tabOverview;
  final String tabRequest;
  final String tabResponse;
  final String tabMock;
  final String tabReplay;
  final String tabSummary;
  final String tabStack;
  final String tabProperties;

  // Header actions & search
  final String searchHint;
  final String noMatches;
  final String previousMatch;
  final String nextMatch;
  final String copyCurl;
  final String shareDetail;

  // Overview
  final String latency;
  final String connectionDetails;
  final String securityTls;
  final String timingAndSize;
  final String tlsVersion;
  final String cipherSuite;
  final String requestTime;
  final String responseTime;
  final String duration;
  final String requestSize;
  final String responseSize;
  final String totalSize;
  final String protocol;
  final String statusCode;
  final String notAvailable;
  final String badgeError;

  // Request & response
  final String requestHeaders;
  final String responseHeaders;
  final String requestBody;
  final String responseBody;
  final String noRequestHeaders;
  final String noResponseHeaders;
  final String noRequestBody;
  final String noResponseBody;

  // Mock
  final String createMockForEndpoint;
  final String noMockForEndpoint;
  final String noMockForEndpointHint;

  // Replay
  final String replayRequest;
  final String replayHint;

  // Event summary & stack
  final String noStackTrace;
  final String noStackTraceHint;
  final String timestamp;
  final String eventLabel;
  final String sourceLabel;
  final String typeLabel;
  final String typeAnr;
  final String typeCrash;
  final String reasonLabel;
  final String screenLabel;
  final String messageLabel;
  final String threadLabel;
  final String blockedForLabel;
  final String topBlockingFrame;
  final String threadsTab;
  final String copyStackTrace;
  final String shareCrashReport;
  final String stackTraceCopied;
  final String noThreadSnapshot;
  final String noThreadSnapshotHint;

  // Replay & edit sheet
  final String replayEditTitle;
  final String pending;
  final String methodLabel;
  final String urlLabel;
  final String headersLabel;
  final String largeBodyNotice;
  final String replaceWithCustomBody;
  final String bodyLabel;
  final String restoreOriginalLargeBody;
  final String sending;
  final String sendReplay;

  // Redesigned request, response, and overview tabs
  final String ssl;
  final String yes;
  final String no;
  final String longPressToCopy;
  final String copiedToClipboardToast;
  final String showFull;
  final String showLess;
  final String tapToExpand;
  final String copyJson;
  final String copyAll;
  final String loadNextTwenty;
  final String headersOnly;
  final String responseLabel;
  final String statusLabel;
  final String statusComplete;
  final String appVersionLabel;
  final String deviceOsLabel;
  final String memoryLabel;
  final String droppedFramesLabel;
  final String threadStateBlocked;
  final String otherThreadsNotCaptured;

  const DetailStrings._({
    required this.language,
    required this.tabOverview,
    required this.tabRequest,
    required this.tabResponse,
    required this.tabMock,
    required this.tabReplay,
    required this.tabSummary,
    required this.tabStack,
    required this.tabProperties,
    required this.searchHint,
    required this.noMatches,
    required this.previousMatch,
    required this.nextMatch,
    required this.copyCurl,
    required this.shareDetail,
    required this.latency,
    required this.connectionDetails,
    required this.securityTls,
    required this.timingAndSize,
    required this.tlsVersion,
    required this.cipherSuite,
    required this.requestTime,
    required this.responseTime,
    required this.duration,
    required this.requestSize,
    required this.responseSize,
    required this.totalSize,
    required this.protocol,
    required this.statusCode,
    required this.notAvailable,
    required this.badgeError,
    required this.requestHeaders,
    required this.responseHeaders,
    required this.requestBody,
    required this.responseBody,
    required this.noRequestHeaders,
    required this.noResponseHeaders,
    required this.noRequestBody,
    required this.noResponseBody,
    required this.createMockForEndpoint,
    required this.noMockForEndpoint,
    required this.noMockForEndpointHint,
    required this.replayRequest,
    required this.replayHint,
    required this.noStackTrace,
    required this.noStackTraceHint,
    required this.timestamp,
    required this.eventLabel,
    required this.sourceLabel,
    required this.typeLabel,
    required this.typeAnr,
    required this.typeCrash,
    required this.reasonLabel,
    required this.screenLabel,
    required this.messageLabel,
    required this.threadLabel,
    required this.blockedForLabel,
    required this.topBlockingFrame,
    required this.threadsTab,
    required this.copyStackTrace,
    required this.shareCrashReport,
    required this.stackTraceCopied,
    required this.noThreadSnapshot,
    required this.noThreadSnapshotHint,
    required this.replayEditTitle,
    required this.pending,
    required this.methodLabel,
    required this.urlLabel,
    required this.headersLabel,
    required this.largeBodyNotice,
    required this.replaceWithCustomBody,
    required this.bodyLabel,
    required this.restoreOriginalLargeBody,
    required this.sending,
    required this.sendReplay,
    required this.ssl,
    required this.yes,
    required this.no,
    required this.longPressToCopy,
    required this.copiedToClipboardToast,
    required this.showFull,
    required this.showLess,
    required this.tapToExpand,
    required this.copyJson,
    required this.copyAll,
    required this.loadNextTwenty,
    required this.headersOnly,
    required this.responseLabel,
    required this.statusLabel,
    required this.statusComplete,
    required this.appVersionLabel,
    required this.deviceOsLabel,
    required this.memoryLabel,
    required this.droppedFramesLabel,
    required this.threadStateBlocked,
    required this.otherThreadsNotCaptured,
  });

  static const english = DetailStrings._(
    language: AppTraceLanguage.english,
    tabOverview: 'Overview',
    tabRequest: 'Request',
    tabResponse: 'Response',
    tabMock: 'Mock',
    tabReplay: 'Replay',
    tabSummary: 'Summary',
    tabStack: 'Stack Trace',
    tabProperties: 'Properties',
    searchHint: 'Search headers, URL, body…',
    noMatches: '0 matches',
    previousMatch: 'Previous match',
    nextMatch: 'Next match',
    copyCurl: 'Copy cURL',
    shareDetail: 'Share',
    latency: 'Latency',
    connectionDetails: 'Connection & Details',
    securityTls: 'Security (TLS / SSL)',
    timingAndSize: 'Timing & Size',
    tlsVersion: 'TLS Version',
    cipherSuite: 'Cipher Suite',
    requestTime: 'Request time',
    responseTime: 'Response time',
    duration: 'Duration',
    requestSize: 'Request size',
    responseSize: 'Response size',
    totalSize: 'Total size',
    protocol: 'Protocol',
    statusCode: 'Status',
    notAvailable: '—',
    badgeError: 'ERR',
    requestHeaders: 'Request Headers',
    responseHeaders: 'Response Headers',
    requestBody: 'Request Body',
    responseBody: 'Response Body',
    noRequestHeaders: 'No request headers were sent with this call.',
    noResponseHeaders: 'No response headers were returned from the server.',
    noRequestBody: 'None attached',
    noResponseBody: 'None returned',
    createMockForEndpoint: 'Create Mock for This Endpoint',
    noMockForEndpoint: 'No Mock for This Endpoint',
    noMockForEndpointHint:
        'Create a mock from this response or fill in the rule below.',
    replayRequest: 'Replay Request',
    replayHint: 'Edit the method, URL, headers, or body and re-send.',
    noStackTrace: 'No stack trace available',
    noStackTraceHint: 'No stack trace was captured for this event.',
    timestamp: 'Timestamp',
    eventLabel: 'Event',
    sourceLabel: 'Source',
    typeLabel: 'Type',
    typeAnr: 'ANR (Application Not Responding)',
    typeCrash: 'Crash',
    reasonLabel: 'Reason',
    screenLabel: 'Screen',
    messageLabel: 'Message',
    threadLabel: 'Thread',
    blockedForLabel: 'Blocked For',
    topBlockingFrame: 'Top Blocking Frame',
    threadsTab: 'Threads',
    copyStackTrace: 'Copy stack trace',
    shareCrashReport: 'Share crash report',
    stackTraceCopied: 'Stack trace copied',
    noThreadSnapshot: 'No thread snapshot available',
    noThreadSnapshotHint: 'Thread snapshots are not captured for this event.',
    replayEditTitle: 'Replay & Edit Request',
    pending: 'Pending',
    methodLabel: 'Method',
    urlLabel: 'URL',
    headersLabel: 'Headers (Key: Value per line)',
    largeBodyNotice: 'The full original payload will be sent on replay without loading it into the text editor.',
    replaceWithCustomBody: 'Replace with custom body',
    bodyLabel: 'Body',
    restoreOriginalLargeBody: 'Restore original large body',
    sending: 'Sending...',
    sendReplay: 'Send Replay',
    ssl: 'SSL',
    yes: 'Yes',
    no: 'No',
    longPressToCopy: 'Long-press any row to copy',
    copiedToClipboardToast: 'Copied to clipboard',
    showFull: 'Show full',
    showLess: 'Collapse',
    tapToExpand: 'Tap to expand',
    copyJson: 'Copy JSON',
    copyAll: 'Copy all',
    loadNextTwenty: 'Load next 20',
    headersOnly: 'Headers',
    responseLabel: 'Response',
    statusLabel: 'Status',
    statusComplete: 'Complete',
    appVersionLabel: 'App Version',
    deviceOsLabel: 'Device / OS',
    memoryLabel: 'Memory',
    droppedFramesLabel: 'Dropped Frames',
    threadStateBlocked: 'BLOCKED',
    otherThreadsNotCaptured: 'Other threads were not captured for this event.',
  );

  static const bangla = DetailStrings._(
    language: AppTraceLanguage.bangla,
    tabOverview: 'সারসংক্ষেপ',
    tabRequest: 'রিকোয়েস্ট',
    tabResponse: 'রেসপন্স',
    tabMock: 'মক',
    tabReplay: 'রিপ্লে',
    tabSummary: 'সারাংশ',
    tabStack: 'স্ট্যাক ট্রেস',
    tabProperties: 'প্রপার্টি',
    searchHint: 'হেডার, URL, বডি খুঁজুন…',
    noMatches: '0 মিল',
    previousMatch: 'আগের মিল',
    nextMatch: 'পরের মিল',
    copyCurl: 'cURL কপি',
    shareDetail: 'শেয়ার',
    latency: 'লেটেন্সি',
    connectionDetails: 'কানেকশন ও বিস্তারিত',
    securityTls: 'সিকিউরিটি (TLS / SSL)',
    timingAndSize: 'সময় ও সাইজ',
    tlsVersion: 'TLS ভার্সন',
    cipherSuite: 'সাইফার স্যুট',
    requestTime: 'রিকোয়েস্ট সময়',
    responseTime: 'রেসপন্স সময়',
    duration: 'সময়কাল',
    requestSize: 'রিকোয়েস্ট সাইজ',
    responseSize: 'রেসপন্স সাইজ',
    totalSize: 'মোট সাইজ',
    protocol: 'প্রোটোকল',
    statusCode: 'স্ট্যাটাস',
    notAvailable: '—',
    badgeError: 'ত্রুটি',
    requestHeaders: 'রিকোয়েস্ট হেডার',
    responseHeaders: 'রেসপন্স হেডার',
    requestBody: 'রিকোয়েস্ট বডি',
    responseBody: 'রেসপন্স বডি',
    noRequestHeaders: 'এই কলে কোনো রিকোয়েস্ট হেডার পাঠানো হয়নি।',
    noResponseHeaders: 'সার্ভার থেকে কোনো রেসপন্স হেডার আসেনি।',
    noRequestBody: 'কোনো বডি যুক্ত নেই',
    noResponseBody: 'কোনো বডি পাওয়া যায়নি',
    createMockForEndpoint: 'এই এন্ডপয়েন্টের জন্য মক তৈরি করুন',
    noMockForEndpoint: 'এই এন্ডপয়েন্টের জন্য কোনো মক নেই',
    noMockForEndpointHint:
        'এই রেসপন্স থেকে মক তৈরি করুন অথবা নিচের রুল পূরণ করুন।',
    replayRequest: 'রিপ্লে রিকোয়েস্ট',
    replayHint: 'মেথড, URL, হেডার বা বডি সম্পাদনা করে আবার পাঠান।',
    noStackTrace: 'কোনো স্ট্যাক ট্রেস পাওয়া যায়নি',
    noStackTraceHint: 'এই ইভেন্টের জন্য কোনো স্ট্যাক ট্রেস ধরা হয়নি।',
    timestamp: 'টাইমস্ট্যাম্প',
    eventLabel: 'ইভেন্ট',
    sourceLabel: 'সোর্স',
    typeLabel: 'টাইপ',
    typeAnr: 'ANR (অ্যাপ্লিকেশন সাড়া দিচ্ছে না)',
    typeCrash: 'ক্র্যাশ',
    reasonLabel: 'কারণ',
    screenLabel: 'স্ক্রিন',
    messageLabel: 'বার্তা',
    threadLabel: 'থ্রেড',
    blockedForLabel: 'ব্লক সময়',
    topBlockingFrame: 'প্রধান ব্লকিং ফ্রেম',
    threadsTab: 'থ্রেডস',
    copyStackTrace: 'স্ট্যাক ট্রেস কপি করুন',
    shareCrashReport: 'ক্র্যাশ রিপোর্ট শেয়ার করুন',
    stackTraceCopied: 'স্ট্যাক ট্রেস কপি হয়েছে',
    noThreadSnapshot: 'কোনো থ্রেড স্ন্যাপশট নেই',
    noThreadSnapshotHint: 'এই ইভেন্টের জন্য থ্রেড স্ন্যাপশট ধরা হয়নি।',
    replayEditTitle: 'রিপ্লে ও এডিট রিকোয়েস্ট',
    pending: 'অপেক্ষমাণ',
    methodLabel: 'মেথড',
    urlLabel: 'URL',
    headersLabel: 'হেডার (প্রতি লাইনে Key: Value)',
    largeBodyNotice:
        'মূল পুরো পে-লোড টেক্সট এডিটরে লোড না করেই রিপ্লের সময় পাঠানো হবে।',
    replaceWithCustomBody: 'কাস্টম বডি দিয়ে বদলান',
    bodyLabel: 'বডি',
    restoreOriginalLargeBody: 'মূল বড় বডি ফিরিয়ে আনুন',
    sending: 'পাঠানো হচ্ছে...',
    sendReplay: 'রিপ্লে পাঠান',
    ssl: 'SSL',
    yes: 'হ্যাঁ',
    no: 'না',
    longPressToCopy: 'যেকোনো সারিতে দীর্ঘক্ষণ চাপ দিয়ে কপি করুন',
    copiedToClipboardToast: 'ক্লিপবোর্ডে কপি হয়েছে',
    showFull: 'পুরোটা দেখুন',
    showLess: 'ছোট করুন',
    tapToExpand: 'বিস্তারিত দেখতে ট্যাপ করুন',
    copyJson: 'JSON কপি',
    copyAll: 'সব কপি করুন',
    loadNextTwenty: 'পরের ২০টি লোড করুন',
    headersOnly: 'হেডার',
    responseLabel: 'রেসপন্স',
    statusLabel: 'স্ট্যাটাস',
    statusComplete: 'সম্পন্ন',
    appVersionLabel: 'অ্যাপ ভার্সন',
    deviceOsLabel: 'ডিভাইস / OS',
    memoryLabel: 'মেমোরি',
    droppedFramesLabel: 'ড্রপড ফ্রেম',
    threadStateBlocked: 'ব্লকড',
    otherThreadsNotCaptured: 'এই ইভেন্টের জন্য অন্য থ্রেড ক্যাপচার হয়নি।',
  );

  /// Returns localized strings for [language].
  static DetailStrings of(AppTraceLanguage language) {
    switch (language) {
      case AppTraceLanguage.english:
        return english;
      case AppTraceLanguage.bangla:
        return bangla;
    }
  }

  bool get _isBangla => language == AppTraceLanguage.bangla;

  String matchCount(int current, int total) =>
      _isBangla ? '$current / $total টি মিল' : '$current / $total matches';

  String endpointMocks(int total, int active) => _isBangla
      ? 'এন্ডপয়েন্ট মক ($total · $active সক্রিয়)'
      : 'Endpoint Mocks ($total · $active active)';

  String blockedMs(int ms) => _isBangla ? 'ব্লকড: $ms ms' : 'Blocked: $ms ms';

  String previousStatus(String status, int durationMs) => _isBangla
      ? 'আগের স্ট্যাটাস: $status ($durationMs ms)'
      : 'Previous status: $status (${durationMs}ms)';

  String largeBodyAttached(String size) => _isBangla
      ? 'বড় রিকোয়েস্ট বডি ($size) যুক্ত'
      : 'Large request body ($size) attached';

  String countLabel(String label, int count) => '$label ($count)';

  String bodyWithSize(String label, String size) => '$label • $size JSON';

  String charCount(int count) => _isBangla ? '$count অক্ষর' : '$count chars';

  String showingLines(int shown, int total) => _isBangla
      ? '$total টির মধ্যে $shown লাইন দেখানো হচ্ছে'
      : 'Showing $shown of $total lines';

  String threadDumpHeader(String name) =>
      _isBangla ? 'থ্রেড ডাম্প ($name):' : 'THREAD DUMP ($name):';

  String objectsSummary(String size, int count) =>
      _isBangla ? '$size • $count অবজেক্ট' : '$size • $count objects';
}
