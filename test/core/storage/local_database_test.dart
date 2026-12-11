import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';
import 'package:kidiimobile/core/storage/last_sync_cubit.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:kidiimobile/features/alerts/data/repositories/alerts_repository.dart';
import 'package:kidiimobile/features/alerts/logic/alerts_cubit.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late LocalDatabase database;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    database = LocalDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
  });
  tearDown(() => database.close());

  test(
    'children refresh from API and fall back to cached records offline',
    () async {
      final remote = _FakeChildrenRemoteDataSource([
        const Child(
          id: 'child-a',
          firstName: 'Amine',
          lastName: 'Benali',
          firstNameAr: 'أمين',
          className: 'Soleil',
          attendanceStatus: ChildAttendanceStatus.present,
        ),
      ]);
      final repository = ChildrenRepository(remote, database: database);

      final refreshed = await repository.fetchMine();
      remote.failure = StateError('offline');
      final cached = await repository.fetchMine();

      expect(refreshed.isFromCache, isFalse);
      expect(refreshed.children.single.id, 'child-a');
      expect(cached.isFromCache, isTrue);
      expect(cached.children.single.firstName, 'Amine');
      expect(cached.children.single.firstNameAr, 'أمين');
      expect(
        cached.children.single.attendanceStatus,
        ChildAttendanceStatus.present,
      );
    },
  );

  test(
    'a successfully cached empty child list is a valid offline result',
    () async {
      final remote = _FakeChildrenRemoteDataSource([]);
      final repository = ChildrenRepository(remote, database: database);

      expect((await repository.fetchMine()).children, isEmpty);
      remote.failure = StateError('offline');
      expect((await repository.fetchMine()).children, isEmpty);
    },
  );

  test('offline cache reads do not update the last-sync time', () async {
    final preferences = AppPreferences();
    final lastSyncCubit = LastSyncCubit(preferences);
    await lastSyncCubit.load();
    final remote = _FakeChildrenRemoteDataSource([
      const Child(
        id: 'child-a',
        firstName: 'Amine',
        lastName: 'Benali',
        className: 'Soleil',
      ),
    ]);
    final demoMode = DemoModeCubit();
    final childrenCubit = ChildrenCubit(
      ChildrenRepository(remote, database: database),
      demoMode,
      preferences: preferences,
      lastSyncCubit: lastSyncCubit,
    );

    await childrenCubit.load();
    final syncedAt = lastSyncCubit.state.lastSyncedAt;
    remote.failure = StateError('offline');
    await childrenCubit.load(force: true);

    expect(syncedAt, isNotNull);
    expect(lastSyncCubit.state.lastSyncedAt, syncedAt);

    await childrenCubit.close();
    await lastSyncCubit.close();
    await demoMode.close();
  });

  test('alert read-state persists and account cache can be cleared', () async {
    final alerts = AlertsRepository(database);

    await alerts.markAllRead('child-a');
    expect(await AlertsRepository(database).loadReadChildIds(), {'child-a'});

    await database.clearAccountCache();

    expect(await alerts.loadReadChildIds(), isEmpty);
  });

  test('AlertsCubit restores read-state after being recreated', () async {
    final demoMode = DemoModeCubit(initialState: true);
    final repository = AlertsRepository(database);
    final firstCubit = AlertsCubit(demoMode, repository: repository);
    await firstCubit.load();
    await firstCubit.markAllRead('child-a');
    await firstCubit.close();

    final reopenedCubit = AlertsCubit(demoMode, repository: repository);
    await reopenedCubit.load();

    expect(reopenedCubit.state.unreadCount('child-a'), 0);

    await reopenedCubit.close();
    await demoMode.close();
  });
}

class _FakeChildrenRemoteDataSource extends ChildrenRemoteDataSource {
  _FakeChildrenRemoteDataSource(this.children) : super(Dio());

  final List<Child> children;
  Object? failure;

  @override
  Future<List<Child>> fetchMine() async {
    final error = failure;
    if (error != null) throw error;
    return children;
  }
}
