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
