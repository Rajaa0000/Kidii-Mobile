import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? s]) : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  Future<String?> readAccess() => _s.read(key: StorageKeys.accessToken);
  Future<String?> readRefresh() => _s.read(key: StorageKeys.refreshToken);
  Future<void> save(String access, String refresh) async {
    await _s.write(key: StorageKeys.accessToken, value: access);
    await _s.write(key: StorageKeys.refreshToken, value: refresh);
  }
  Future<void> clear() => _s.deleteAll();
}

final tokenStorageProvider = Provider<TokenStorage>((_) => TokenStorage());
