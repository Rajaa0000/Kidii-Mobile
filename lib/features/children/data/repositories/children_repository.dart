import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:sqflite/sqflite.dart';

class ChildrenFetchResult {
  const ChildrenFetchResult({
    required this.children,
    required this.isFromCache,
  });

  final List<Child> children;
  final bool isFromCache;
}

class ChildrenRepository {
  ChildrenRepository(this._remote, {LocalDatabase? database})
    : _database = database ?? LocalDatabase.instance;

  final ChildrenRemoteDataSource _remote;
  final LocalDatabase _database;
  int _cacheGeneration = 0;

  Future<ChildrenFetchResult> fetchMine() async {
    final generation = _cacheGeneration;
    late final List<Child> children;
    try {
      children = await _remote.fetchMine();
    } catch (error) {
      if (generation != _cacheGeneration) throw ApiException.from(error);
      final cachedChildren = await _readCachedChildren();
      if (generation != _cacheGeneration) throw ApiException.from(error);
      if (cachedChildren != null) {
        return ChildrenFetchResult(children: cachedChildren, isFromCache: true);
      }
      throw ApiException.from(error);
    }

    await _writeCachedChildren(children, generation);
    return ChildrenFetchResult(children: children, isFromCache: false);
  }

  void invalidateCache() => _cacheGeneration++;

  Future<List<Child>?> _readCachedChildren() async {
    final database = await _database.database;
    final cacheMarker = await database.query(
      'sync_metadata',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['children_cached'],
      limit: 1,
    );
    if (cacheMarker.isEmpty) return null;

    final rows = await database.query('children', orderBy: 'sort_order');
    return rows.map(_childFromRow).toList(growable: false);
  }

  Future<void> _writeCachedChildren(
    List<Child> children,
    int generation,
  ) async {
    final database = await _database.database;
    await database.transaction((transaction) async {
      if (generation != _cacheGeneration) return;
      await transaction.delete('children');
      for (var index = 0; index < children.length; index++) {
        final child = children[index];
        await transaction.insert('children', {
          'id': child.id,
          'sort_order': index,
          'first_name': child.firstName,
          'last_name': child.lastName,
          'class_name': child.className,
          'first_name_ar': child.firstNameAr,
          'last_name_ar': child.lastNameAr,
          'class_name_ar': child.classNameAr,
          'attendance_status': child.attendanceStatus?.name,
        });
      }
      await transaction.insert('sync_metadata', {
        'key': 'children_cached',
        'value': '1',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  Child _childFromRow(Map<String, Object?> row) {
    final attendanceStatus = row['attendance_status'] as String?;
    final parsedStatus = switch (attendanceStatus) {
      'present' => ChildAttendanceStatus.present,
      'absent' => ChildAttendanceStatus.absent,
      'notMarked' || 'notArrived' => ChildAttendanceStatus.notMarked,
      _ => null,
    };
    return Child(
      id: row['id'] as String,
      firstName: row['first_name'] as String,
      lastName: row['last_name'] as String,
      className: row['class_name'] as String,
      firstNameAr: row['first_name_ar'] as String?,
      lastNameAr: row['last_name_ar'] as String?,
      classNameAr: row['class_name_ar'] as String?,
      attendanceStatus: parsedStatus,
    );
  }
}
