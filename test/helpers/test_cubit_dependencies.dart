import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/device/notification_permission_cubit.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/alerts/logic/alerts_cubit.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';
import 'package:kidiimobile/features/devices/data/device_repository.dart';
import 'package:kidiimobile/features/food_restrictions/logic/food_restrictions_cubit.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';
import 'package:kidiimobile/features/food_restrictions/data/repositories/food_restrictions_repository.dart';
import 'package:go_router/go_router.dart';

class TestCubitDependencies {
  TestCubitDependencies({
    required Locale locale,
    List<Child> children = _demoChildren,
    bool demoMode = false,
    AuthStatus authStatus = AuthStatus.signedOut,
    PermissionsService? permissions,
  }) {
    tokenStorage = _TestTokenStorage();
    authRepository = _TestAuthRepository(tokenStorage);
    permissionsService = permissions ?? _TestPermissionsService();
    demoModeCubit = DemoModeCubit(initialState: demoMode);
    settingsReturnCubit = SettingsReturnCubit();
    localeCubit = LocaleCubit(initialLocale: locale);
    authCubit = AuthCubit(
      authRepository: authRepository,
      tokenStorage: tokenStorage,
      demoMode: demoModeCubit,
      settingsReturn: settingsReturnCubit,
      deviceRepository: DeviceRepository(Dio()),
      initialStatus: authStatus,
    );
    childrenCubit = ChildrenCubit(
      _TestChildrenRepository(children),
      demoModeCubit,
      initialState: ChildrenState(
        status: ChildrenStatus.loaded,
        children: children,
      ),
    );
    alertsCubit = AlertsCubit(demoModeCubit);
    notificationPermissionCubit = NotificationPermissionCubit(
      permissionsService,
    );
    foodRestrictionsRepository = _MemoryFoodRestrictionsRepository();
    foodRestrictionsCubit = FoodRestrictionsCubit(foodRestrictionsRepository);
    routerRefresh = RouterRefreshListenable(authCubit, settingsReturnCubit);
    router = createAppRouter(authCubit, settingsReturnCubit, routerRefresh);
  }

  late final TokenStorage tokenStorage;
  late final AuthRepository authRepository;
  late final PermissionsService permissionsService;
  late final DemoModeCubit demoModeCubit;
  late final SettingsReturnCubit settingsReturnCubit;
  late final LocaleCubit localeCubit;
  late final AuthCubit authCubit;
  late final ChildrenCubit childrenCubit;
  late final AlertsCubit alertsCubit;
  late final NotificationPermissionCubit notificationPermissionCubit;
  late final FoodRestrictionsCubit foodRestrictionsCubit;
  late final FoodRestrictionsRepository foodRestrictionsRepository;
  late final RouterRefreshListenable routerRefresh;
  late final GoRouter router;

  Widget wrap(Widget child) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider<AuthRepository>.value(value: authRepository),
      RepositoryProvider<PermissionsService>.value(value: permissionsService),
    ],
    child: MultiBlocProvider(
      providers: [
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
      ],
      child: child,
    ),
  );

  Future<void> close() async {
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

class _TestTokenStorage extends TokenStorage {
  @override
  Future<String?> readAccess() async => null;
}

class _TestAuthRepository extends AuthRepository {
  _TestAuthRepository(TokenStorage tokens)
    : super(AuthRemoteDataSource(Dio()), tokens);
}

class _TestChildrenRepository extends ChildrenRepository {
  _TestChildrenRepository(this.children)
    : super(ChildrenRemoteDataSource(Dio()));

  final List<Child> children;

  @override
  Future<List<Child>> fetchMine() async => children;
}

class _TestPermissionsService extends PermissionsService {
  @override
  Future<bool> notificationsGranted() async => true;
}

class _MemoryFoodRestrictionsRepository implements FoodRestrictionsRepository {
  final _byChild = <String, List<FoodRestriction>>{};
  static const _sampleRestrictions = [
    FoodRestriction.template(FoodRestrictionTemplate.peanuts),
    FoodRestriction.template(FoodRestrictionTemplate.milk),
  ];

  @override
  Future<List<FoodRestriction>> loadForChild(String childId) async =>
      List.of(_byChild[childId] ?? _sampleRestrictions);

  @override
  Future<void> saveForChild(
    String childId,
    List<FoodRestriction> restrictions,
  ) async {
    _byChild[childId] = List.of(restrictions);
  }
}

const _demoChildren = [
  Child(
    id: 'demo-amine',
    firstName: 'Amine',
    lastName: 'Benali',
    firstNameAr: 'أمين',
    lastNameAr: 'بن علي',
    className: 'Classe Soleil',
    classNameAr: 'قسم الشمس',
    attendanceStatus: ChildAttendanceStatus.present,
  ),
  Child(
    id: 'demo-lina',
    firstName: 'Lina',
    lastName: 'Benali',
    firstNameAr: 'لينة',
    lastNameAr: 'بن علي',
    className: 'Classe Étoile',
    classNameAr: 'قسم النجمة',
    attendanceStatus: ChildAttendanceStatus.notArrived,
  ),
  Child(
    id: 'demo-yacine',
    firstName: 'Yacine',
    lastName: 'Benali',
    firstNameAr: 'ياسين',
    lastNameAr: 'بن علي',
    className: 'Classe Lune',
    classNameAr: 'قسم القمر',
    attendanceStatus: ChildAttendanceStatus.absent,
  ),
];
