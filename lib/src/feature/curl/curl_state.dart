import 'package:apptrace_flutter/src/core/network/apptrace_core_network.dart';

/// State for the cURL tab: pasted input, in-flight send flag, and the last
/// replay result (kept after editing the input, as Android does).
class CurlState {
  final String input;
  final bool isSending;
  final NetworkReplayResult? lastResult;

  const CurlState({this.input = '', this.isSending = false, this.lastResult});

  ParsedCurlRequest? get parsedCurl => CurlParser.parse(input);

  bool get canSend => !isSending && parsedCurl != null;

  CurlState copyWith({
    String? input,
    bool? isSending,
    NetworkReplayResult? lastResult,
  }) {
    return CurlState(
      input: input ?? this.input,
      isSending: isSending ?? this.isSending,
      lastResult: lastResult ?? this.lastResult,
    );
  }
}
