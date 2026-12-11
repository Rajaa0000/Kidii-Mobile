import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase({this.factory, this.databasePath});

  static final instance = LocalDatabase();

  final DatabaseFactory? factory;
  final String? databasePath;
  Future<Database>? _databaseFuture;

  Future<Database> get database async {
    final existing = _databaseFuture;
    if (existing != null) return existing;

    final opening = _open();
    _databaseFuture = opening;
    try {
      return await opening;
    } catch (_) {
      _databaseFuture = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = this.factory ?? databaseFactory;
    final databasePath =
        this.databasePath ??
        path.join(await factory.getDatabasesPath(), 'kidii.db');
    return factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (database, version) => _createSchema(database),
        onUpgrade: (database, oldVersion, newVersion) async {
          if (oldVersion < 1) await _createSchema(database);
          if (oldVersion < 2) {
            await database.execute(
              'ALTER TABLE food_restrictions ADD COLUMN remote_id TEXT',
            );
          }
        },
      ),
    );
  }

  Future<void> clearAccountCache() async {
    final database = await this.database;
    await database.transaction((transaction) async {
      await transaction.delete('children');
      await transaction.delete(
        'sync_metadata',
        where: 'key = ?',
        whereArgs: ['children_cached'],
      );
      await transaction.delete('alert_read_state');
    });
  }

  Future<void> close() async {
    final opening = _databaseFuture;
    if (opening == null) return;
    await (await opening).close();
    if (identical(_databaseFuture, opening)) _databaseFuture = null;
  }

  Future<void> _createSchema(Database database) async {
    await database.execute('''
      CREATE TABLE children (
        id TEXT PRIMARY KEY,
        sort_order INTEGER NOT NULL,
        first_name TEXT NOT NULL,
        last_name TEXT NOT NULL,
        class_name TEXT NOT NULL,
        first_name_ar TEXT,
        last_name_ar TEXT,
        class_name_ar TEXT,
        attendance_status TEXT
      )
    ''');
    await database.execute('''
      CREATE TABLE sync_metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE food_restriction_state (
        child_id TEXT PRIMARY KEY
      )
    ''');
    await database.execute('''
      CREATE TABLE food_restrictions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        child_id TEXT NOT NULL,
        sort_order INTEGER NOT NULL,
        name TEXT NOT NULL,
        is_allergy INTEGER NOT NULL,
        template TEXT,
        remote_id TEXT,
        UNIQUE (child_id, sort_order)
      )
    ''');
    await database.execute('''
      CREATE TABLE alert_read_state (
        child_id TEXT PRIMARY KEY,
        is_read INTEGER NOT NULL
      )
    ''');
    await database.execute('''
      CREATE TABLE database_migrations (
        migration_id TEXT PRIMARY KEY
      )
    ''');
  }
}
