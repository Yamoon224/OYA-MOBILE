import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../domain/user.dart';

class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  /// The signed-in user, or null when there is no valid token.
  Future<User?> current() async {
    if (await _api.store.read(ApiClient.tokenKey) == null) return null;
    try {
      return User.fromJson((await _api.get('/me'))['user'] as Json);
    } on ApiException catch (error) {
      if (error.status == 401) return null;
      rethrow;
    }
  }

  Future<User> signIn({
    required String email,
    required String password,
    String? code,
  }) => _session('/auth/login', {
    'email': email,
    'password': password,
    if (code != null && code.isNotEmpty) 'code': code,
  });

  Future<User> register({
    required String name,
    required String email,
    required String password,
    String? phone,
    bool marketingConsent = false,
  }) => _session('/auth/register', {
    'name': name,
    'email': email,
    'password': password,
    'phone': (phone == null || phone.isEmpty) ? null : phone,
    'marketing_consent': marketingConsent,
  });

  Future<User> _session(String path, Json body) async {
    final json = await _api.post(path, body: body);
    await _api.store.write(ApiClient.tokenKey, json['token'] as String);
    return User.fromJson(json['user'] as Json);
  }

  Future<void> signOut() async {
    try {
      await _api.post('/auth/logout');
    } on ApiException {
      // The local session is closed even if the server cannot be reached.
    } finally {
      await _api.store.delete(ApiClient.tokenKey);
    }
  }

  Future<void> resendVerification() => _api.post('/auth/email/resend');

  Future<void> forgotPassword(String email) =>
      _api.post('/auth/forgot-password', body: {'email': email});
}
