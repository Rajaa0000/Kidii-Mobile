import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

final settingsReturnPendingProvider = StateProvider<bool>((ref) => false);

Future<void> persistSettingsReturnState({required bool demoMode}) async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.setBool(StorageKeys.settingsReturnPending, true);
  await preferences.setBool(StorageKeys.settingsReturnDemoMode, demoMode);
}

Future<void> clearSettingsReturnState() async {
  final preferences = await SharedPreferences.getInstance();
  await preferences.remove(StorageKeys.settingsReturnPending);
  await preferences.remove(StorageKeys.settingsReturnDemoMode);
}
