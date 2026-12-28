/// Source of the device push token.
///
/// Push needs a Firebase project owned by the operator. Until one is configured,
/// [NoPushTokens] is used and nothing is registered on the server.
abstract interface class PushTokens {
  Future<String?> token();
}

class NoPushTokens implements PushTokens {
  const NoPushTokens();

  @override
  Future<String?> token() async => null;
}
