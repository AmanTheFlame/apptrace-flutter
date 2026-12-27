/// Outcome of the clear-feed confirmation sheet. The sheet resolves to `null`
/// when dismissed or cancelled; otherwise [doNotAskAgain] reports the
/// "Don't ask again" checkbox state at the moment Clear was tapped.
class ClearFeedConfirmResult {
  final bool doNotAskAgain;

  const ClearFeedConfirmResult({required this.doNotAskAgain});
}
