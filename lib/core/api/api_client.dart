import 'package:dio/dio.dart';

import '../l10n/strings.dart';
import '../storage/secure_store.dart';
import 'api_exception.dart';

typedef Json = Map<String, dynamic>;

/// The only place that talks HTTP. Repositories build on it.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.store,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: '$baseUrl/api/v1',
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 20),
           headers: {'Accept': 'application/json'},
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await store.read(tokenKey);
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
      ),
    );
  }

  static const tokenKey = 'auth_token';

  final SecureStore store;
  final Dio _dio;

  /// Called when the server no longer accepts the stored token.
  void Function()? onSessionExpired;

  Future<Json> get(String path, {Json? query, Map<String, String>? headers}) =>
      _send('GET', path, query: query, headers: headers);

  Future<Json> post(String path, {Json? body, Map<String, String>? headers}) =>
      _send('POST', path, body: body, headers: headers);

  Future<Json> put(String path, {Json? body}) => _send('PUT', path, body: body);

  Future<Json> patch(String path, {Json? body}) =>
      _send('PATCH', path, body: body);

  Future<Json> delete(String path, {Json? body}) =>
      _send('DELETE', path, body: body);

  Future<Json> _send(
    String method,
    String path, {
    Json? query,
    Json? body,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: body,
        queryParameters: query,
        options: Options(method: method, headers: headers),
      );
      final data = response.data;
      return data is Json ? data : <String, dynamic>{};
    } on DioException catch (error) {
      throw await _translate(error);
    }
  }

  Future<ApiException> _translate(DioException error) async {
    final response = error.response;
    if (response == null) return const ApiException.offline();

    if (response.statusCode == 401 && await store.read(tokenKey) != null) {
      await store.delete(tokenKey);
      onSessionExpired?.call();
    }

    final data = response.data;
    if (data is Map) {
      final errors = data['errors'];
      final first = errors is Map && errors.isNotEmpty
          ? errors.values.first
          : null;
      final message = first is List && first.isNotEmpty
          ? first.first
          : (data['detail'] ?? data['title']);
      return ApiException(
        response.statusCode ?? 500,
        '${data['code'] ?? 'error'}',
        '${message ?? S.unexpected}',
      );
    }
    return ApiException(response.statusCode ?? 500, 'error', S.unexpected);
  }
}
