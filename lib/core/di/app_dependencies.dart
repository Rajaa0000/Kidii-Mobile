import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/device/notification_permission_cubit.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/network/api_client.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/alerts/logic/alerts_cubit.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';
import 'package:kidiimobile/features/devices/data/device_repository.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/features/food_restrictions/logic/food_restrictions_cubit.dart';
import 'package:kidiimobile/features/food_restrictions/data/repositories/food_restrictions_repository.dart';

class AppDependencies {
  AppDependencies() {
    final auth = authCubit;
    childrenCubit;
    alertsCubit;
    notificationPermissionCubit;
    router;
    unawaited(auth.restoreSession());
  }

  final tokenStorage = TokenStorage();
  final permissionsService = PermissionsService();
  final demoModeCubit = DemoModeCubit();
  final settingsReturnCubit = SettingsReturnCubit();
  final localeCubit = LocaleCubit();

  late final Dio dio = createApiClient(
    tokenStorage,
    localeCubit.state.languageCode,
    () => authCubit.expire(),
  );
  late final AuthRepository authRepository = AuthRepository(
    AuthRemoteDataSource(dio),
    tokenStorage,
  );
  late final DeviceRepository deviceRepository = DeviceRepository(dio);
  late final AuthCubit authCubit = AuthCubit(
    authRepository: authRepository,
    tokenStorage: tokenStorage,
    demoMode: demoModeCubit,
    settingsReturn: settingsReturnCubit,
    deviceRepository: deviceRepository,
  );
  late final ChildrenRepository childrenRepository = ChildrenRepository(
    ChildrenRemoteDataSource(dio),
  );
  late final ChildrenCubit childrenCubit = ChildrenCubit(
    childrenRepository,
    demoModeCubit,
  );
  late final AlertsCubit alertsCubit = AlertsCubit(demoModeCubit);
  late final NotificationPermissionCubit notificationPermissionCubit =
      NotificationPermissionCubit(permissionsService);
  late final FoodRestrictionsRepository foodRestrictionsRepository =
      LocalFoodRestrictionsRepository();
  late final FoodRestrictionsCubit foodRestrictionsCubit =
      FoodRestrictionsCubit(foodRestrictionsRepository);
  late final RouterRefreshListenable routerRefresh = RouterRefreshListenable(
    authCubit,
    settingsReturnCubit,
  );
  late final GoRouter router = createAppRouter(
    authCubit,
    settingsReturnCubit,
    routerRefresh,
  );

  List<RepositoryProvider> get repositoryProviders => [
    RepositoryProvider<TokenStorage>.value(value: tokenStorage),
    RepositoryProvider<AuthRepository>.value(value: authRepository),
    RepositoryProvider<ChildrenRepository>.value(value: childrenRepository),
    RepositoryProvider<DeviceRepository>.value(value: deviceRepository),
    RepositoryProvider<FoodRestrictionsRepository>.value(
      value: foodRestrictionsRepository,
    ),
    RepositoryProvider<PermissionsService>.value(value: permissionsService),
  ];

  List<BlocProvider> get blocProviders => [
    BlocProvider<LocaleCubit>.value(value: localeCubit),
    BlocProvider<DemoModeCubit>.value(value: demoModeCubit),
    BlocProvider<SettingsReturnCubit>.value(value: settingsReturnCubit),
    BlocProvider<AuthCubit>.value(value: authCubit),
    BlocProvider<ChildrenCubit>.value(value: childrenCubit),
    BlocProvider<AlertsCubit>.value(value: alertsCubit),
    BlocProvider<NotificationPermissionCubit>.value(
      value: notificationPermissionCubit,
    ),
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
      alertsCubit.close(),
      notificationPermissionCubit.close(),
      foodRestrictionsCubit.close(),
    ]);
  }
}
