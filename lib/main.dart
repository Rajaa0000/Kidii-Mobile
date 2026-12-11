import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kidiimobile/app.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  await LocalDatabase.instance.database;
  runApp(const KidiiApp());
}
