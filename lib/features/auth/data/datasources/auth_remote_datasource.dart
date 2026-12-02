import 'package:dio/dio.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/auth/data/models/auth_tokens.dart';

/// Talks to the API only. No state, no error mapping (the repository does that).
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._dio);
  final Dio _dio;

  Future<AuthTokens> login(String email, String password) async {
    final res = await _dio.post(ApiEndpoints.login, data: {'email': email, 'password': password});
    return AuthTokens.fromJson(res.data as Map<String, dynamic>);
  }

  /// First time only: the backend checks the email was registered by the kindergarten, then emails a code.
  Future<void> register(String email, String password) =>
      _dio.post(ApiEndpoints.register, data: {'email': email, 'password': password});

  Future<AuthTokens> verifyCode(String email, String code) async {
    final res = await _dio.post(ApiEndpoints.verifyCode, data: {'email': email, 'code': code});
    return AuthTokens.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> resendCode(String email) => _dio.post(ApiEndpoints.resendCode, data: {'email': email});

  Future<void> logout() => _dio.post(ApiEndpoints.logout);
}
