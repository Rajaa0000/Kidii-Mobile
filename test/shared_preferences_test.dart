import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/device/notification_settings_cubit.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';
import 'package:kidiimobile/core/storage/last_sync_cubit.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:kidiimobile/core/storage/welcome_seen_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/auth/presentation/screens/login_screen.dart';
import 'package:kidiimobile/features/auth/presentation/screens/welcome_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_cubit_dependencies.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('selected child is restored by a new ChildrenCubit', () async {
    final preferences = AppPreferences();
    final demoMode = DemoModeCubit();
    final repository = _ChildrenRepository([
      const Child(
        id: 'amine',
        firstName: 'Amine',
        lastName: 'Benali',
        className: 'Soleil',
      ),
      const Child(
        id: 'lina',
        firstName: 'Lina',
        lastName: 'Benali',
        className: 'Étoile',
      ),
    ]);

    final firstCubit = ChildrenCubit(
      repository,
      demoMode,
      preferences: preferences,
    );
    await firstCubit.load();
    await firstCubit.selectChild('lina');
    await firstCubit.close();

    final reopenedCubit = ChildrenCubit(
      repository,
      demoMode,
      preferences: preferences,
    );
    await reopenedCubit.load();
    expect(reopenedCubit.state.selectedChildId, 'lina');
    await reopenedCubit.close();
    await demoMode.close();
  });

  test('notification preference is restored by a new cubit', () async {
    final preferences = AppPreferences();
    final firstCubit = NotificationSettingsCubit(preferences);
    await firstCubit.load();
    await firstCubit.setEnabled(false);
    expect(firstCubit.state.isEnabled, isFalse);
    await firstCubit.close();

    final reopenedCubit = NotificationSettingsCubit(preferences);
    await reopenedCubit.load();
    expect(reopenedCubit.state.isEnabled, isFalse);
    await reopenedCubit.close();
  });

  test('last sync time persists and determines refresh age', () async {
    final preferences = AppPreferences();
    final firstCubit = LastSyncCubit(preferences);
    const syncedAt = '2026-12-09T12:00:00Z';
    final timestamp = DateTime.parse(syncedAt);
    await firstCubit.recordSync(time: timestamp);
    await firstCubit.close();

    final reopenedCubit = LastSyncCubit(preferences);
    await reopenedCubit.load();
    expect(reopenedCubit.state.lastSyncedAt, timestamp);
    expect(
      reopenedCubit.shouldRefresh(
        now: timestamp.add(const Duration(minutes: 9)),
      ),
      isFalse,
    );
    expect(
      reopenedCubit.shouldRefresh(
        now: timestamp.add(const Duration(minutes: 10)),
      ),
      isTrue,
    );
    await reopenedCubit.close();
  });

  test('welcome seen state persists by the next launch', () async {
    final preferences = AppPreferences();
    final firstCubit = WelcomeSeenCubit(preferences);
    await firstCubit.markSeen();
    expect(firstCubit.state.hasSeen, isTrue);
    await firstCubit.close();

    final reopenedCubit = WelcomeSeenCubit(preferences);
    await reopenedCubit.load();
    expect(reopenedCubit.state.hasSeen, isTrue);
    await reopenedCubit.close();
  });

  testWidgets('a previously seen welcome screen is skipped on launch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({StorageKeys.welcomeSeen: true});
    final preferences = AppPreferences(
      preferences: await SharedPreferences.getInstance(),
    );
    final dependencies = TestCubitDependencies(
      locale: const Locale('fr'),
      preferences: preferences,
    );
    addTearDown(dependencies.close);

    await tester.pumpWidget(_app(dependencies));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsNothing);
  });

  testWidgets('viewing the welcome screen records it as seen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = AppPreferences(
      preferences: await SharedPreferences.getInstance(),
    );
    final dependencies = TestCubitDependencies(
      locale: const Locale('fr'),
      preferences: preferences,
    );
    addTearDown(dependencies.close);

    await tester.pumpWidget(_app(dependencies));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(await preferences.readWelcomeSeen(), isTrue);
  });
}

Widget _app(TestCubitDependencies dependencies) => dependencies.wrap(
  MaterialApp.router(
    locale: const Locale('fr'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.cream,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.sage,
        primary: AppColors.sage,
      ),
    ),
    routerConfig: dependencies.router,
  ),
);

class _ChildrenRepository extends ChildrenRepository {
  _ChildrenRepository(this.children) : super(ChildrenRemoteDataSource(Dio()));

  final List<Child> children;

  @override
  Future<ChildrenFetchResult> fetchMine() async =>
      ChildrenFetchResult(children: children, isFromCache: false);
}
