import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:kidiimobile/core/config/env.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';

/// Adds the access token, and on a 401 refreshes it once and replays the request.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._bare, this._onExpired);
  final TokenStorage _tokens;
  final Dio _bare; // no interceptors, used for refresh and replay
  final VoidCallback _onExpired;

  bool _isAuthCall(RequestOptions o) =>
      o.path.startsWith(ApiEndpoints.authPrefix);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokens.readAccess();
    if (token != null && !_isAuthCall(options))
      options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 || _isAuthCall(err.requestOptions))
      return handler.next(err);
    final refresh = await _tokens.readRefresh();
    if (refresh == null) {
      _onExpired();
      return handler.next(err);
    }
    try {
      final res = await _bare.post(
        ApiEndpoints.refresh,
        data: {'refresh': refresh},
      );
      final response = res.data as Map<String, dynamic>;
      final tokenResponse = response['tokens'] is Map<String, dynamic>
          ? response['tokens'] as Map<String, dynamic>
          : response;
      final access =
          (tokenResponse['access'] ?? tokenResponse['accessToken']) as String;
      final returnedRefresh =
          tokenResponse['refresh'] ?? tokenResponse['refreshToken'];
      await _tokens.save(
        access,
        returnedRefresh is String ? returnedRefresh : refresh,
      );
      final opts = err.requestOptions
        ..headers['Authorization'] = 'Bearer $access';
      return handler.resolve(await _bare.fetch(opts));
    } on DioException catch (refreshError) {
      if (refreshError.response?.statusCode == 401 ||
          refreshError.response?.statusCode == 403) {
        await _tokens.clear();
        _onExpired();
      }
      return handler.next(err);
    }
  }
}

Dio createApiClient(
  TokenStorage tokenStorage,
  String Function() languageCode,
  VoidCallback onAuthExpired,
) {
  final options = BaseOptions(
    baseUrl: Env.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  );
  final bare = Dio(options);
  final dio = Dio(options)
    ..interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) {
          options.headers['Accept-Language'] = languageCode();
          handler.next(options);
        },
      ),
      AuthInterceptor(tokenStorage, bare, onAuthExpired),
    ]);
  if (Env.enableLogs)
    dio.interceptors.add(
      LogInterceptor(requestBody: false, responseBody: false),
    );
  return dio;
}
