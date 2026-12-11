import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/network/api_client.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';
import 'package:kidiimobile/core/storage/last_sync_cubit.dart';
import 'package:kidiimobile/core/storage/local_database.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/core/storage/welcome_seen_cubit.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';
import 'package:kidiimobile/features/home/data/home_remote_datasource.dart';
import 'package:kidiimobile/features/home/logic/home_cubit.dart';
import 'package:kidiimobile/features/parent_data/data/parent_data_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/features/food_restrictions/logic/food_restrictions_cubit.dart';
import 'package:kidiimobile/features/food_restrictions/data/repositories/food_restrictions_repository.dart';

class AppDependencies {
  AppDependencies() {
    final auth = authCubit;
    childrenCubit;
    lastSyncCubit;
    welcomeSeenCubit;
    router;
    unawaited(auth.restoreSession());
  }

  final tokenStorage = TokenStorage();
  final appPreferences = AppPreferences();
  final localDatabase = LocalDatabase.instance;
  final demoModeCubit = DemoModeCubit();
  final settingsReturnCubit = SettingsReturnCubit();
  final localeCubit = LocaleCubit();

  late final Dio dio = createApiClient(
    tokenStorage,
    () => localeCubit.state.languageCode,
    () => authCubit.expire(),
  );
  late final AuthRepository authRepository = AuthRepository(
    AuthRemoteDataSource(dio),
    tokenStorage,
  );
  late final AuthCubit authCubit = AuthCubit(
    authRepository: authRepository,
    tokenStorage: tokenStorage,
    demoMode: demoModeCubit,
    settingsReturn: settingsReturnCubit,
    clearUserCache: _clearAccountData,
    onSessionVerified: (session) {
      final language = session.language;
      if (language != null && (language == 'ar' || language == 'fr')) {
        localeCubit.setLocale(Locale(language));
      }
    },
  );
  late final ChildrenRepository childrenRepository = ChildrenRepository(
    ChildrenRemoteDataSource(dio),
    database: localDatabase,
  );
  late final ChildrenCubit childrenCubit = ChildrenCubit(
    childrenRepository,
    demoModeCubit,
    preferences: appPreferences,
    lastSyncCubit: lastSyncCubit,
  );
  late final HomeCubit homeCubit = HomeCubit(
    HomeRemoteDataSource(dio),
    demoModeCubit,
  );
  late final ParentDataRepository parentDataRepository = ParentDataRepository(
    dio,
  );
  late final LastSyncCubit lastSyncCubit = LastSyncCubit(appPreferences);
  late final WelcomeSeenCubit welcomeSeenCubit = WelcomeSeenCubit(
    appPreferences,
  );
  late final FoodRestrictionsRepository foodRestrictionsRepository =
      ApiFoodRestrictionsRepository(
        dio: dio,
        cache: LocalFoodRestrictionsRepository(database: localDatabase),
        isDemoMode: () => demoModeCubit.state,
      );
  late final FoodRestrictionsCubit foodRestrictionsCubit =
      FoodRestrictionsCubit(foodRestrictionsRepository);
  late final RouterRefreshListenable routerRefresh = RouterRefreshListenable(
    authCubit,
    settingsReturnCubit,
    welcomeSeenCubit,
  );
  late final GoRouter router = createAppRouter(
    authCubit,
    settingsReturnCubit,
    welcomeSeenCubit,
    routerRefresh,
  );

  List<RepositoryProvider> get repositoryProviders => [
    RepositoryProvider<TokenStorage>.value(value: tokenStorage),
    RepositoryProvider<AppPreferences>.value(value: appPreferences),
    RepositoryProvider<LocalDatabase>.value(value: localDatabase),
    RepositoryProvider<AuthRepository>.value(value: authRepository),
    RepositoryProvider<ChildrenRepository>.value(value: childrenRepository),
    RepositoryProvider<ParentDataRepository>.value(value: parentDataRepository),
    RepositoryProvider<FoodRestrictionsRepository>.value(
      value: foodRestrictionsRepository,
    ),
  ];

  List<BlocProvider> get blocProviders => [
    BlocProvider<LocaleCubit>.value(value: localeCubit),
    BlocProvider<DemoModeCubit>.value(value: demoModeCubit),
    BlocProvider<SettingsReturnCubit>.value(value: settingsReturnCubit),
    BlocProvider<AuthCubit>.value(value: authCubit),
    BlocProvider<ChildrenCubit>.value(value: childrenCubit),
    BlocProvider<HomeCubit>.value(value: homeCubit),
    BlocProvider<LastSyncCubit>.value(value: lastSyncCubit),
    BlocProvider<WelcomeSeenCubit>.value(value: welcomeSeenCubit),
    BlocProvider<FoodRestrictionsCubit>.value(value: foodRestrictionsCubit),
  ];

  Future<void> dispose() async {
    router.dispose();
    routerRefresh.dispose();
    await Future.wait([
      localeCubit.close(),
      demoModeCubit.close(),
      settingsReturnCubit.close(),
      authCubit.close(),
      childrenCubit.close(),
      homeCubit.close(),
      lastSyncCubit.close(),
      welcomeSeenCubit.close(),
      foodRestrictionsCubit.close(),
      localDatabase.close(),
    ]);
  }

  Future<void> _clearAccountData() async {
    childrenRepository.invalidateCache();
    childrenCubit.clearAccountData();
    homeCubit.clear();
    await localDatabase.clearAccountCache();
    await lastSyncCubit.clear();
  }
}
