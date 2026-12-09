import 'package:flutter/material.dart';
import 'package:kidiimobile/app.dart';
import 'package:kidiimobile/core/device/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const KidiiApp());
}
