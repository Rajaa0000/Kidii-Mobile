import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/config/env.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/auth/application/providers/auth_providers.dart';

/// Adds the access token, and on a 401 refreshes it once and replays the request.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._bare, this._onExpired);
  final TokenStorage _tokens;
  final Dio _bare; // no interceptors, used for refresh and replay
  final VoidCallback _onExpired;

  bool _isAuthCall(RequestOptions o) => o.path.startsWith(ApiEndpoints.authPrefix);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.readAccess();
    if (token != null && !_isAuthCall(options)) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 || _isAuthCall(err.requestOptions)) return handler.next(err);
    final refresh = await _tokens.readRefresh();
    if (refresh == null) {
      _onExpired();
      return handler.next(err);
    }
    try {
      final res = await _bare.post(ApiEndpoints.refresh, data: {'refreshToken': refresh});
      final access = res.data['accessToken'] as String;
      await _tokens.save(access, (res.data['refreshToken'] as String?) ?? refresh);
      final opts = err.requestOptions..headers['Authorization'] = 'Bearer $access';
      return handler.resolve(await _bare.fetch(opts));
    } catch (_) {
      await _tokens.clear();
      _onExpired();
      return handler.next(err);
    }
  }
}

final dioProvider = Provider<Dio>((ref) {
  final options = BaseOptions(
    baseUrl: Env.apiBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json', 'Accept-Language': ref.read(localeProvider).languageCode},
  );
  final bare = Dio(options);
  final dio = Dio(options)
    ..interceptors.add(AuthInterceptor(
      ref.read(tokenStorageProvider),
      bare,
      () => ref.read(authControllerProvider.notifier).expire(),
    ));
  if (Env.enableLogs) dio.interceptors.add(LogInterceptor(requestBody: false, responseBody: false));
  return dio;
});
