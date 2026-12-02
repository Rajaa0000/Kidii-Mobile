import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('French settings show account information and switch language',
      (tester) async {
    await _pumpSettings(tester, const Locale('fr'));

    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.text('Numéro de téléphone'), findsOneWidget);
    expect(find.text('Mes enfants'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Activées'), findsOneWidget);
    expect(find.text('Kidii · version 1.0'), findsOneWidget);

    await tester.tap(find.text('Langue'));
    await tester.pumpAndSettle();
    expect(find.text('Arabe'), findsOneWidget);
    await tester.tap(find.text('Arabe'));
    await tester.pumpAndSettle();

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('رقم الهاتف'), findsOneWidget);
    expect(find.text('أطفالي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic settings render without overflow', (tester) async {
    await _pumpSettings(tester, const Locale('ar'));

    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('اتصل بالروضة'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    expect(find.text('كيديي · الإصدار 1.0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('notifications can be enabled and disabled from settings',
      (tester) async {
    final permissions = _FakePermissionsService(granted: false);
    await _pumpSettings(
      tester,
      const Locale('fr'),
      permissions: permissions,
    );

    expect(find.text('Désactivées'), findsOneWidget);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(permissions.requestCount, 1);
    expect(permissions.settingsCount, 0);
    expect(find.text('Activées'), findsOneWidget);

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(permissions.settingsCount, 1);

    permissions.granted = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Désactivées'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpSettings(
  WidgetTester tester,
  Locale initialLocale, {
  _FakePermissionsService? permissions,
}) async {
  SharedPreferences.setMockInitialValues({});
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final permissionService =
      permissions ?? _FakePermissionsService(granted: true);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        permissionsProvider.overrideWith((ref) => permissionService),
        localeProvider.overrideWith(
          () => _TestLocaleController(initialLocale),
        ),
        childrenProvider.overrideWith(
          (ref) async => const [
            Child(
              id: 'child-1',
              firstName: 'Amine',
              lastName: 'Benali',
              firstNameAr: 'أمين',
              lastNameAr: 'بن علي',
              className: 'Classe Soleil',
            ),
            Child(
              id: 'child-2',
              firstName: 'Lina',
              lastName: 'Benali',
              firstNameAr: 'لينة',
              lastNameAr: 'بن علي',
              className: 'Classe Étoile',
            ),
          ],
        ),
      ],
      child: const _SettingsApp(),
    ),
  );
  await tester.pumpAndSettle();
}

class _SettingsApp extends ConsumerWidget {
  const _SettingsApp();

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp(
        locale: ref.watch(localeProvider),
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
        home: const SettingsScreen(),
      );
}

class _TestLocaleController extends LocaleController {
  _TestLocaleController(this.initialLocale);

  final Locale initialLocale;

  @override
  Locale build() => initialLocale;

  @override
  Future<void> set(Locale locale) async {
    state = locale;
  }
}

class _FakePermissionsService extends PermissionsService {
  _FakePermissionsService({required this.granted});

  bool granted;
  int requestCount = 0;
  int settingsCount = 0;

  @override
  Future<bool> notificationsGranted() async => granted;

  @override
  Future<bool> requestNotifications() async {
    requestCount++;
    granted = true;
    return true;
  }

  @override
  Future<bool> openSettings() async {
    settingsCount++;
    return true;
  }
}
