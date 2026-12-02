import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/storage/settings_return_state.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/auth/application/providers/auth_providers.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('a restored demo session returns directly to settings',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.settingsReturnPending: true,
      StorageKeys.settingsReturnDemoMode: true,
    });

    final container = ProviderContainer(
      overrides: [
        settingsReturnPendingProvider.overrideWith((ref) => true),
        demoModeProvider.overrideWith((ref) => true),
        localeProvider.overrideWith(_FrenchLocaleController.new),
        tokenStorageProvider.overrideWith(
          (ref) => _NoAccessTokenStorage(),
        ),
        childrenProvider.overrideWith(
          (ref) async => const [
            Child(
              id: 'demo-child',
              firstName: 'Amine',
              lastName: 'Benali',
              className: 'Classe Soleil',
            ),
          ],
        ),
        notificationPermissionProvider.overrideWith((ref) async => true),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) => MaterialApp.router(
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
            routerConfig: ref.watch(routerProvider),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(container.read(authControllerProvider), AuthStatus.signedIn);
    expect(container.read(settingsReturnPendingProvider), isFalse);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(StorageKeys.settingsReturnPending), isNull);
    expect(tester.takeException(), isNull);
  });
}

class _FrenchLocaleController extends LocaleController {
  @override
  Locale build() => const Locale('fr');
}

class _NoAccessTokenStorage extends TokenStorage {
  @override
  Future<String?> readAccess() async => null;
}
