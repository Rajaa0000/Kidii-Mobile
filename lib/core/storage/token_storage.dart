import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? s])
    : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  Future<String?> readAccess() => _s.read(key: StorageKeys.accessToken);
  Future<String?> readRefresh() => _s.read(key: StorageKeys.refreshToken);
  Future<void> save(String access, String refresh) async {
    try {
      await _s.write(key: StorageKeys.accessToken, value: access);
      await _s.write(key: StorageKeys.refreshToken, value: refresh);
    } catch (_) {
      await clear();
      rethrow;
    }
  }

  Future<void> clear() async {
    await _s.delete(key: StorageKeys.accessToken);
    await _s.delete(key: StorageKeys.refreshToken);
  }
}
