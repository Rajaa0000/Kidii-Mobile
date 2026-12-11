import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';

abstract interface class FoodRestrictionsRepository {
  Future<List<FoodRestriction>> loadForChild(String childId);

  Future<void> saveForChild(String childId, List<FoodRestriction> restrictions);
}

class LocalFoodRestrictionsRepository implements FoodRestrictionsRepository {
  LocalFoodRestrictionsRepository({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  static const _sampleRestrictions = [
    FoodRestriction.template(FoodRestrictionTemplate.peanuts),
    FoodRestriction.template(FoodRestrictionTemplate.milk),
  ];

  @override
  Future<List<FoodRestriction>> loadForChild(String childId) async {
    final restrictions = await _readAll();
    return restrictions[childId] ?? _sampleRestrictions;
  }

  @override
  Future<void> saveForChild(
    String childId,
    List<FoodRestriction> restrictions,
  ) async {
    final allRestrictions = await _readAll();
    allRestrictions[childId] = List.of(restrictions);
    await _storage.write(
      key: StorageKeys.foodRestrictionsByChild,
      value: jsonEncode({
        for (final entry in allRestrictions.entries)
          entry.key: {
            'restrictions': [
              for (final restriction in entry.value) restriction.toJson(),
            ],
          },
      }),
    );
  }

  Future<Map<String, List<FoodRestriction>>> _readAll() async {
    final stored = await _storage.read(
      key: StorageKeys.foodRestrictionsByChild,
    );
    if (stored == null) return {};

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
}
