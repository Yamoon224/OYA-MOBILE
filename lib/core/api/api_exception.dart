import '../l10n/strings.dart';

/// An error answered by the API (RFC 9457), or a network failure.
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message);

  const ApiException.offline() : this(0, 'offline', S.offline);

  final int status;
  final String code;
  final String message;

  bool get isOffline => status == 0;

  @override
  String toString() => message;
}
