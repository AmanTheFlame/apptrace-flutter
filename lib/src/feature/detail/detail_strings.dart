/// Detail-screen copy ported from `apptrace_detail_*` Android resources.
class DetailStrings {
  const DetailStrings._();

  static const tabOverview = 'Overview';
  static const tabRequest = 'Request';
  static const tabResponse = 'Response';
  static const tabMock = 'Mock';
  static const tabReplay = 'Replay';
  static const tabSummary = 'Summary';
  static const tabStack = 'Stack Trace';
  static const tabDetails = 'Details';
  static const tabProperties = 'Properties';

  static const searchHint = 'Search headers, URL, body…';
  static const searching = 'Searching…';
  static String matchCount(int current, int total) =>
      '$current / $total matches';
  static const noMatches = '0 matches';
  static const previousMatch = 'Previous match';
  static const nextMatch = 'Next match';
  static const copyCurl = 'Copy cURL';
  static const shareDetail = 'Share';

  static const latency = 'Latency';
  static const connectionDetails = 'Connection & Details';
  static const securityTls = 'Security (TLS / SSL)';
  static const timingAndSize = 'Timing & Size';
  static const tlsVersion = 'TLS Version';
  static const cipherSuite = 'Cipher Suite';
  static const requestTime = 'Request time';
  static const responseTime = 'Response time';
  static const duration = 'Duration';
  static const requestSize = 'Request size';
  static const responseSize = 'Response size';
  static const totalSize = 'Total size';
  static const protocol = 'Protocol';
  static const statusCode = 'Status';
  static const notAvailable = '—';

  static const requestHeaders = 'Request Headers';
  static const responseHeaders = 'Response Headers';
  static const requestBody = 'Request Body';
  static const responseBody = 'Response Body';
  static const noRequestHeaders = 'No request headers were sent with this call.';
  static const noResponseHeaders =
      'No response headers were returned from the server.';
  static const noRequestBody = 'None attached';
  static const noResponseBody = 'None returned';

  static const createMockForEndpoint = 'Create Mock for This Endpoint';
  static const noMockForEndpoint = 'No Mock for This Endpoint';
  static const noMockForEndpointHint =
      'Create a mock from this response or fill in the rule below.';
  static String endpointMocks(int total, int active) =>
      'Endpoint Mocks ($total · $active active)';

  static const replayRequest = 'Replay Request';
  static const replayHint = 'Edit the method, URL, headers, or body and re-send.';

  static const noStackTrace = 'No stack trace available';
  static const noStackTraceHint = 'No stack trace was captured for this event.';
  static String blockedMs(int ms) => 'Blocked: $ms ms';
  static const timestamp = 'Timestamp';
  static const eventLabel = 'Event';
  static const sourceLabel = 'Source';
  static const typeLabel = 'Type';
  static const badgeMocked = 'MOCKED';
  static const badgeError = 'ERR';
}
