import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  AppPreferences({SharedPreferences? preferences})
    : _preferencesFuture = preferences == null
          ? null
          : Future.value(preferences);

  Future<SharedPreferences>? _preferencesFuture;

  Future<SharedPreferences> get _preferences =>
      _preferencesFuture ??= SharedPreferences.getInstance();

  Future<String?> readSelectedChildId() async =>
      (await _preferences).getString(StorageKeys.selectedChildId);

  Future<void> writeSelectedChildId(String? childId) async {
    final preferences = await _preferences;
    final saved = childId == null
        ? await preferences.remove(StorageKeys.selectedChildId)
        : await preferences.setString(StorageKeys.selectedChildId, childId);
    if (!saved) throw StateError('Could not save the selected child.');
  }

  Future<bool> readNotificationsEnabled() async =>
      (await _preferences).getBool(StorageKeys.notificationsEnabled) ?? true;

  Future<void> writeNotificationsEnabled(bool enabled) async {
    final saved = await (await _preferences).setBool(
      StorageKeys.notificationsEnabled,
      enabled,
    );
    if (!saved) throw StateError('Could not save the notification setting.');
  }

  Future<DateTime?> readLastSyncAt() async {
    final timestamp = (await _preferences).getInt(StorageKeys.lastSyncAt);
    return timestamp == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(timestamp, isUtc: true);
  }

  Future<void> writeLastSyncAt(DateTime time) async {
    final saved = await (await _preferences).setInt(
      StorageKeys.lastSyncAt,
      time.toUtc().millisecondsSinceEpoch,
    );
    if (!saved) throw StateError('Could not save the last sync time.');
  }

  Future<void> clearLastSyncAt() async {
    final removed = await (await _preferences).remove(StorageKeys.lastSyncAt);
    if (!removed) throw StateError('Could not clear the last sync time.');
  }

  Future<bool> readWelcomeSeen() async =>
      (await _preferences).getBool(StorageKeys.welcomeSeen) ?? false;

  Future<void> writeWelcomeSeen() async {
    final saved = await (await _preferences).setBool(
      StorageKeys.welcomeSeen,
      true,
    );
    if (!saved) throw StateError('Could not save the welcome-screen state.');
  }
}
