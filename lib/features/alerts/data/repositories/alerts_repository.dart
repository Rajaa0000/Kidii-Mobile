import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:sqflite/sqflite.dart';

class AlertsRepository {
  AlertsRepository(this._database);

  final LocalDatabase _database;

  Future<Set<String>> loadReadChildIds() async {
    final database = await _database.database;
    final rows = await database.query(
      'alert_read_state',
      columns: ['child_id'],
      where: 'is_read = ?',
      whereArgs: [1],
    );
    return rows.map((row) => row['child_id'] as String).toSet();
  }

  Future<void> markAllRead(String childId) async {
    final database = await _database.database;
    await database.insert('alert_read_state', {
      'child_id': childId,
      'is_read': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
