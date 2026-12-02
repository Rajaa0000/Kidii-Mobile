import 'package:kidiimobile/core/config/mock_auth.dart';
import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/models/auth_tokens.dart';

/// Coordinates the datasource and the secure token storage, and turns any error into an [ApiException].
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

  Future<void> _save(AuthTokens t) => _tokens.save(t.accessToken, t.refreshToken);

  /// Every sign-in after the first: email and password only, no code.
  Future<void> login(String email, String password) => _guard(() async => _save(await _remote.login(email, password)));

  Future<void> register(String email, String password) {
    if (kMockAuth) return Future.delayed(const Duration(milliseconds: 600)); // dummy: no email is sent
    return _guard(() => _remote.register(email, password));
  }

  Future<void> verifyCode(String email, String code) => _guard(() async => _save(await _remote.verifyCode(email, code)));

  Future<void> resendCode(String email) {
    if (kMockAuth) return Future.delayed(const Duration(milliseconds: 400));
    return _guard(() => _remote.resendCode(email));
  }

  Future<void> logout() async {
    try {
      await _remote.logout();
    } catch (_) {/* sign out locally even when offline */}
    await _tokens.clear();
  }
}
