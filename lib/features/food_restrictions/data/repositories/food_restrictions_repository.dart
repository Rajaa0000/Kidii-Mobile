import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';
import 'package:sqflite/sqflite.dart';

abstract interface class FoodRestrictionsRepository {
  Future<List<FoodRestriction>> loadForChild(String childId);

  Future<void> saveForChild(String childId, List<FoodRestriction> restrictions);
}

class ApiFoodRestrictionsRepository implements FoodRestrictionsRepository {
  ApiFoodRestrictionsRepository({
    required Dio dio,
    required LocalFoodRestrictionsRepository cache,
    required bool Function() isDemoMode,
  }) : _dio = dio,
       _cache = cache,
       _isDemoMode = isDemoMode;

  final Dio _dio;
  final LocalFoodRestrictionsRepository _cache;
  final bool Function() _isDemoMode;

  @override
  Future<List<FoodRestriction>> loadForChild(String childId) async {
    if (_isDemoMode()) return _cache.loadForChild(childId);
    try {
      final response = await _dio.get(ApiEndpoints.childRestrictions(childId));
      final rows = _restrictionRows(response.data);
      final restrictions = rows.map(FoodRestriction.fromJson).toList();
      await _cache.saveForChild(childId, restrictions);
      return restrictions;
    } on DioException catch (error) {
      if (error.response != null && error.response!.statusCode! < 500) {
        rethrow;
      }
      final cached = await _cache.loadCachedForChild(childId);
      if (cached != null) return cached;
      rethrow;
    }
  }

  @override
  Future<void> saveForChild(
    String childId,
    List<FoodRestriction> restrictions,
  ) async {
    if (_isDemoMode()) {
      return _cache.saveForChild(childId, restrictions);
    }
    final previous = await _cache.loadCachedForChild(childId) ?? const [];
    final retainedIds = restrictions.map((item) => item.id).whereType<String>();
    for (final item in previous) {
      if (item.id != null && !retainedIds.contains(item.id)) {
        await _dio.delete(ApiEndpoints.restriction(childId, item.id!));
      }
    }
    for (final item in restrictions.where((item) => item.id == null)) {
      await _dio.post(
        ApiEndpoints.childRestrictions(childId),
        data: {'food': item.name, 'allergy_or_not': item.isAllergy},
      );
    }
    final response = await _dio.get(ApiEndpoints.childRestrictions(childId));
    final updated = _restrictionRows(response.data)
        .map(FoodRestriction.fromJson)
        .toList();
    await _cache.saveForChild(childId, updated);
  }

  List<Object?> _restrictionRows(Object? data) {
    if (data is List) return data.cast<Object?>();
    if (data is Map<String, dynamic>) {
      if (data['data'] != null) return _restrictionRows(data['data']);
      final restrictions = data['restrictions'] ?? data['results'];
      if (restrictions is List) return restrictions.cast<Object?>();
    }
    throw const FormatException('Restrictions response has an invalid shape.');
  }
}

class LocalFoodRestrictionsRepository implements FoodRestrictionsRepository {
  LocalFoodRestrictionsRepository({
    LocalDatabase? database,
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _database = database ?? LocalDatabase.instance,
       _storage = storage;

  final LocalDatabase _database;
  final FlutterSecureStorage _storage;
  Future<void>? _migration;

  static const _sampleRestrictions = [
    FoodRestriction.template(FoodRestrictionTemplate.peanuts),
    FoodRestriction.template(FoodRestrictionTemplate.milk),
  ];

  @override
  Future<List<FoodRestriction>> loadForChild(String childId) async {
    await _ensureMigrated();
    final database = await _database.database;
    final savedState = await database.query(
      'food_restriction_state',
      columns: ['child_id'],
      where: 'child_id = ?',
      whereArgs: [childId],
      limit: 1,
    );
    if (savedState.isEmpty) return _sampleRestrictions;

    return _loadRows(database, childId);
  }

  Future<List<FoodRestriction>?> loadCachedForChild(String childId) async {
    await _ensureMigrated();
    final database = await _database.database;
    final savedState = await database.query(
      'food_restriction_state',
      columns: ['child_id'],
      where: 'child_id = ?',
      whereArgs: [childId],
      limit: 1,
    );
    if (savedState.isEmpty) return null;
    return _loadRows(database, childId);
  }

  Future<List<FoodRestriction>> _loadRows(
    Database database,
    String childId,
  ) async {
    final rows = await database.query(
      'food_restrictions',
      where: 'child_id = ?',
      whereArgs: [childId],
      orderBy: 'sort_order',
    );
    return rows.map(_restrictionFromRow).toList(growable: false);
  }

  @override
  Future<void> saveForChild(
    String childId,
    List<FoodRestriction> restrictions,
  ) async {
    await _ensureMigrated();
    final database = await _database.database;
    await database.transaction((transaction) async {
      await transaction.insert('food_restriction_state', {
        'child_id': childId,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      await transaction.delete(
        'food_restrictions',
        where: 'child_id = ?',
        whereArgs: [childId],
      );
      for (var index = 0; index < restrictions.length; index++) {
        final restriction = restrictions[index];
        await transaction.insert('food_restrictions', {
          'child_id': childId,
          'sort_order': index,
          'name': restriction.name,
          'is_allergy': restriction.isAllergy ? 1 : 0,
          'template': restriction.template?.name,
          'remote_id': restriction.id,
        });
      }
    });
  }

  Future<void> _ensureMigrated() async {
    final migration = _migration ??= _migrateLegacyStorage();
    try {
      await migration;
    } catch (_) {
      _migration = null;
      rethrow;
    }
  }

  Future<void> _migrateLegacyStorage() async {
    final database = await _database.database;
    final completed = await database.query(
      'database_migrations',
      columns: ['migration_id'],
      where: 'migration_id = ?',
      whereArgs: ['food_restrictions_from_secure_storage_v1'],
      limit: 1,
    );
    if (completed.isNotEmpty) {
      await _storage.delete(key: StorageKeys.foodRestrictionsByChild);
      return;
    }

    final stored = await _storage.read(
      key: StorageKeys.foodRestrictionsByChild,
    );
    final restrictionsByChild = stored == null ? null : _decodeLegacy(stored);

    await database.transaction((transaction) async {
      for (final entry
          in restrictionsByChild?.entries ??
              const <MapEntry<String, List<FoodRestriction>>>[]) {
        await transaction.insert('food_restriction_state', {
          'child_id': entry.key,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
        for (var index = 0; index < entry.value.length; index++) {
          final restriction = entry.value[index];
          await transaction.insert('food_restrictions', {
            'child_id': entry.key,
            'sort_order': index,
            'name': restriction.name,
            'is_allergy': restriction.isAllergy ? 1 : 0,
            'template': restriction.template?.name,
          });
        }
      }
      await transaction.insert('database_migrations', {
        'migration_id': 'food_restrictions_from_secure_storage_v1',
      });
    });

    await _storage.delete(key: StorageKeys.foodRestrictionsByChild);
  }

  Map<String, List<FoodRestriction>> _decodeLegacy(String stored) {
    final decoded = jsonDecode(stored);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored food restrictions must be a map.');
    }

    return decoded.map((childId, value) {
      if (value is Map<String, dynamic>) {
        final storedRestrictions = value['restrictions'];
        if (storedRestrictions is! List) {
          throw const FormatException(
            'Stored child food restrictions must be a list.',
          );
        }
        return MapEntry(
          childId,
          storedRestrictions
              .map(FoodRestriction.fromJson)
              .toList(growable: false),
        );
      }
      if (value is! List) {
        throw const FormatException(
          'Stored child food restrictions must be a list.',
        );
      }

      final legacyRestrictions = value
          .map(FoodRestriction.fromJson)
          .toList(growable: false);
      return MapEntry(childId, [..._sampleRestrictions, ...legacyRestrictions]);
    });
  }

  FoodRestriction _restrictionFromRow(Map<String, Object?> row) {
    final template = switch (row['template']) {
      null => null,
      'peanuts' => FoodRestrictionTemplate.peanuts,
      'milk' => FoodRestrictionTemplate.milk,
      _ => throw const FormatException('Stored food restriction is invalid.'),
    };
    return FoodRestriction(
      id: row['remote_id'] as String?,
      name: row['name'] as String,
      isAllergy: row['is_allergy'] == 1,
      template: template,
    );
  }
}
