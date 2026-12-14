/// Firestore could not reach the server, so it answered from the phone's cache only.
///
/// Used when "the document is missing" can't be trusted: without a connection Firestore
/// reports a missing document even when it exists on the server.
class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'OfflineException: no connection to Firestore';
}
