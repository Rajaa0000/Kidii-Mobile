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

  Future<void> login(String email, String password) => _guard(() async {
    final response = await _remote.login(email, password);
    await _save(AuthTokens.fromJson(response));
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

}
