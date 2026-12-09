import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/features/attendance/presentation/widgets/attendance_scaffold.dart';

import 'helpers/test_cubit_dependencies.dart';

void main() {
  testWidgets(
    'Presence opens child picker and returns with new child selected',
    (tester) async {
      final dependencies = TestCubitDependencies(locale: const Locale('fr'));
      addTearDown(dependencies.close);
      dependencies.authCubit.enterDemoMode();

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
      await tester.tap(find.text('Amine Benali'));
      await tester.pumpAndSettle();

      dependencies.router.go('/home/attendance');
      await tester.pumpAndSettle();
      expect(find.byType(PresenceScreen), findsOneWidget);
      expect(find.text('Amine'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('presence-child-avatar')));
      await tester.pumpAndSettle();
      expect(find.text('Qui souhaitez-vous voir ?'), findsOneWidget);

      await tester.tap(find.text('Lina Benali'));
      await tester.pumpAndSettle();
      expect(find.byType(PresenceScreen), findsOneWidget);
      expect(find.text('Lina'), findsOneWidget);
      final selectedChild = dependencies.childrenCubit.state.selectedChild!;
      final avatar = tester.widget<InitialsAvatar>(
        find.byKey(const ValueKey('presence-child-avatar')),
      );
      expect(avatar.colorSeed, selectedChild.fullName);
      expect(tester.takeException(), isNull);
    },
  );
}
