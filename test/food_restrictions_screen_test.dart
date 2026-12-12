import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';
import 'package:kidiimobile/features/food_restrictions/data/repositories/food_restrictions_repository.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:kidiimobile/features/food_restrictions/presentation/screens/food_restrictions_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers/test_cubit_dependencies.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  testWidgets('adding a food restriction closes the dialog and shows it', (
    tester,
  ) async {
    final dependencies = TestCubitDependencies(locale: const Locale('fr'));
    addTearDown(dependencies.close);

    await tester.pumpWidget(
      dependencies.wrap(
        MaterialApp(
          locale: const Locale('fr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const FoodRestrictionsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajouter une restriction'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    await tester.enterText(find.byType(TextField), 'No peanuts');
    await tester.tap(find.byKey(const ValueKey('restriction-allergy-toggle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(find.text('No peanuts'), findsOneWidget);
    expect(find.text('Ne peut pas manger'), findsNothing);
    expect(find.text('Allergie'), findsNWidgets(3));
    expect(
      dependencies.foodRestrictionsCubit.state.restrictions.last.isAllergy,
      isTrue,
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);

    await dependencies.childrenCubit.selectChild('demo-lina');
    await tester.pumpAndSettle();
    expect(find.text('No peanuts'), findsNothing);

    await dependencies.childrenCubit.selectChild('demo-amine');
    await tester.pumpAndSettle();
    expect(find.text('No peanuts'), findsOneWidget);

    await tester.tap(find.text('Ajouter une restriction'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Preference');
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    expect(find.text('Preference'), findsOneWidget);
    expect(find.text('Autre restriction'), findsNothing);
    expect(find.text('Allergie'), findsNWidgets(3));
    expect(
      dependencies.foodRestrictionsCubit.state.restrictions.last.isAllergy,
      isFalse,
    );

    final peanutsDeleteButton = find.byKey(
      const ValueKey('delete-restriction-0'),
    );
    await tester.ensureVisible(peanutsDeleteButton);
    await tester.tap(peanutsDeleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Supprimer cette restriction ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Cacahuètes'), findsOneWidget);

    await tester.tap(peanutsDeleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    expect(find.text('Cacahuètes'), findsNothing);
    expect(find.text('Lait'), findsOneWidget);

    await dependencies.childrenCubit.selectChild('demo-lina');
    await tester.pumpAndSettle();
    expect(find.text('Cacahuètes'), findsOneWidget);
    await dependencies.childrenCubit.selectChild('demo-amine');
    await tester.pumpAndSettle();
    expect(find.text('Cacahuètes'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('local restrictions persist separately for each child', () async {
    final storage = _MemorySecureStorage();
    final database = _testDatabase();
    addTearDown(database.close);
    final firstSession = LocalFoodRestrictionsRepository(
      database: database,
      storage: storage,
    );
    await firstSession.saveForChild('child-a', [
      const FoodRestriction(name: 'Milk', isAllergy: true),
    ]);
    await firstSession.saveForChild('child-b', [
      const FoodRestriction(name: 'Nuts'),
    ]);

    final nextSession = LocalFoodRestrictionsRepository(
      database: database,
      storage: storage,
    );
    final childARestrictions = await nextSession.loadForChild('child-a');
    final childBRestrictions = await nextSession.loadForChild('child-b');
    expect(childARestrictions.single.name, 'Milk');
    expect(childARestrictions.single.isAllergy, isTrue);
    expect(childBRestrictions.single.name, 'Nuts');
    expect(childBRestrictions.single.isAllergy, isFalse);
  });

  test('legacy string restrictions load as non-allergies', () async {
    final storage = _MemorySecureStorage().._stored = '{"child-a":["Milk"]}';
    final database = _testDatabase();
    addTearDown(database.close);
    final repository = LocalFoodRestrictionsRepository(
      database: database,
      storage: storage,
    );

    final restrictions = await repository.loadForChild('child-a');
    expect(restrictions, hasLength(3));
    expect(restrictions.last.name, 'Milk');
    expect(restrictions.last.isAllergy, isFalse);
  });

  test(
    'legacy restrictions are removed after they migrate successfully',
    () async {
      final storage = _MemorySecureStorage()
        .._stored =
            '{"child-a":{"restrictions":[{"name":"Milk","isAllergy":true}]}}';
      final database = _testDatabase();
      addTearDown(database.close);
      final repository = LocalFoodRestrictionsRepository(
        database: database,
        storage: storage,
      );

      final migrated = await repository.loadForChild('child-a');

      expect(migrated.single.name, 'Milk');
      expect(migrated.single.isAllergy, isTrue);
      expect(storage._stored, isNull);
    },
  );

  test(
    'sample restrictions can be deleted without returning on reload',
    () async {
      final storage = _MemorySecureStorage();
      final database = _testDatabase();
      addTearDown(database.close);
      final repository = LocalFoodRestrictionsRepository(
        database: database,
        storage: storage,
      );
      final initial = await repository.loadForChild('child-a');
      expect(initial.map((restriction) => restriction.template), [
        FoodRestrictionTemplate.peanuts,
        FoodRestrictionTemplate.milk,
      ]);

      await repository.saveForChild('child-a', [initial.last]);
      final nextSession = LocalFoodRestrictionsRepository(
        database: database,
        storage: storage,
      );
      final saved = await nextSession.loadForChild('child-a');
      expect(saved, hasLength(1));
      expect(saved.single.template, FoodRestrictionTemplate.milk);

      await nextSession.saveForChild('child-a', []);
      expect(
        await LocalFoodRestrictionsRepository(
          database: database,
          storage: storage,
        ).loadForChild('child-a'),
        isEmpty,
      );
    },
  );

  test('backend restriction fields are parsed correctly', () {
    final restriction = FoodRestriction.fromJson({
      'id': 42,
      'food': 'Peanuts',
      'allergy_or_not': true,
    });

    expect(restriction.id, '42');
    expect(restriction.name, 'Peanuts');
    expect(restriction.isAllergy, isTrue);
  });
}

LocalDatabase _testDatabase() => LocalDatabase(
  factory: databaseFactoryFfi,
  databasePath: inMemoryDatabasePath,
);

class _MemorySecureStorage extends FlutterSecureStorage {
  String? _stored;

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => _stored;

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _stored = value;
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _stored = null;
  }
}
