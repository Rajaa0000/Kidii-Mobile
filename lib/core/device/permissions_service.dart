import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

/// Only what the MVP needs. The specification stores no photos and uses no location,
/// so camera and GPS permissions are intentionally not requested. Add them here when a feature needs them.
class PermissionsService {
  Future<bool> notificationsGranted() async =>
      (await Permission.notification.status).isGranted;
  Future<bool> requestNotifications() async =>
      (await Permission.notification.request()).isGranted;
  Future<bool> openSettings() => openAppSettings();
}

final permissionsProvider =
    Provider<PermissionsService>((_) => PermissionsService());

final notificationPermissionProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(permissionsProvider).notificationsGranted();
});
