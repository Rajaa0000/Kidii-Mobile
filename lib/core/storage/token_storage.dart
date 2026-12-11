import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';

class TokenStorage {
  TokenStorage([FlutterSecureStorage? s])
    : _s = s ?? const FlutterSecureStorage();
  final FlutterSecureStorage _s;

  Future<String?> readAccess() => _s.read(key: StorageKeys.accessToken);
  Future<String?> readRefresh() => _s.read(key: StorageKeys.refreshToken);
  Future<String> getOrCreateDeviceId() async {
    final existing = await _s.read(key: StorageKeys.deviceId);
    if (existing != null && existing.isNotEmpty) return existing;

    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0'));
    final groups = hex.join();
    final id =
        '${groups.substring(0, 8)}-${groups.substring(8, 12)}-'
        '${groups.substring(12, 16)}-${groups.substring(16, 20)}-'
        '${groups.substring(20)}';
    await _s.write(key: StorageKeys.deviceId, value: id);
    return id;
  }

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
