import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/models/auth_tokens.dart';

class AuthRepository {
  AuthRepository(this._remote, this._tokens);
  final AuthRemoteDataSource _remote;
  final TokenStorage _tokens;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<void> _save(AuthTokens tokens) =>
      _tokens.save(tokens.accessToken, tokens.refreshToken);

  Future<bool> login(String email, String password) => _guard(() async {
    final deviceId = await _tokens.getOrCreateDeviceId();
    final response = await _remote.login(email, password, deviceId);
    if (_hasTokens(response)) {
      await _save(AuthTokens.fromJson(response));
      return false;
    }
    final requiresVerification =
        response['requires_verification'] == true ||
        response['requires_code'] == true ||
        response['code_required'] == true ||
        response['verification_required'] == true ||
        response['status'] == 'verification_required';
    return requiresVerification || !_hasTokens(response);
  });

  Future<void> signup(String email, String password) => _guard(() async {
    final deviceId = await _tokens.getOrCreateDeviceId();
    await _remote.signup(email, password, deviceId);
  });

  Future<void> verifyCode(String email, String code, {required bool isLogin}) =>
      _guard(() async {
        final deviceId = await _tokens.getOrCreateDeviceId();
        final tokens = isLogin
            ? await _remote.verifyLogin(email, code, deviceId)
            : await _remote.verifySignup(email, code, deviceId);
        await _save(tokens);
      });

  Future<void> resendCode(String email, {required bool isLogin}) =>
      _guard(() async {
        await _remote.resendCode(email, isLogin ? 'login' : 'signup');
      });

  Future<SessionCheck?> verifyCurrentSession() => _guard(() async {
    final access = await _tokens.readAccess();
    if (access == null) return null;
    final result = await _remote.checkSession(
      access,
      await _tokens.readRefresh(),
    );
    if (result.tokens != null) await _save(result.tokens!);
    return result;
  });

  Future<void> setLanguage(String language) =>
      _guard(() => _remote.setLanguage(language));

  Future<ParentSession> fetchProfile() => _guard(() => _remote.fetchProfile());

  Future<void> logout() async {
    final refresh = await _tokens.readRefresh();
    try {
      await _guard(() => _remote.logout(refresh));
    } on ApiException catch (error) {
      if (error.statusCode != 401 && error.statusCode != 403) rethrow;
    } finally {
      await _tokens.clear();
    }
  }

  Future<void> clearTokens() => _tokens.clear();

  bool _hasTokens(Map<String, dynamic> response) {
    final tokens = response['tokens'];
    if (tokens is Map) return true;
    return response['access'] is String ||
        response['access_token'] is String ||
        response['accessToken'] is String;
  }
}
