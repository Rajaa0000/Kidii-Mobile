import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/test_cubit_dependencies.dart';

void main() {
  testWidgets('a restored demo session returns directly to settings', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      StorageKeys.settingsReturnPending: true,
      StorageKeys.settingsReturnDemoMode: true,
    });

    final dependencies = TestCubitDependencies(
      locale: const Locale('fr'),
      demoMode: true,
      authStatus: AuthStatus.unknown,
      children: const [
        Child(
          id: 'demo-child',
          firstName: 'Amine',
          lastName: 'Benali',
          className: 'Classe Soleil',
        ),
      ],
    );
    addTearDown(dependencies.close);
    await dependencies.settingsReturnCubit.prepare(demoMode: true);
    unawaited(dependencies.authCubit.restoreSession());

    await tester.pumpWidget(
      dependencies.wrap(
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(dependencies.authCubit.state, AuthStatus.signedIn);
    expect(dependencies.settingsReturnCubit.state, isFalse);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool(StorageKeys.settingsReturnPending), isNull);
    expect(tester.takeException(), isNull);
  });
}
