import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/home/presentation/screens/home_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'helpers/test_cubit_dependencies.dart';

void main() {
  testWidgets('French home matches the reference copy without overflows', (
    tester,
  ) async {
    await _pumpHome(tester, const Locale('fr'));

    expect(find.text('Les Petits Anges'), findsOneWidget);
    expect(find.text('Présent'), findsOneWidget);
    expect(find.text('Arrivé à 08:15'), findsOneWidget);
    expect(find.text('Repas : Couscous aux légumes'), findsOneWidget);
    expect(find.text('Prochain : dessin à 10:00'), findsNothing);
    expect(find.text('Mis à jour à l’instant'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic home matches the reference copy without overflows', (
    tester,
  ) async {
    await _pumpHome(tester, const Locale('ar'));

    expect(find.text('روضة الملائكة الصغار'), findsOneWidget);
    expect(find.text('حاضر'), findsOneWidget);
    expect(find.text('وصل الساعة 08:15'), findsOneWidget);
    expect(find.text('الوجبة: Couscous aux légumes'), findsOneWidget);
    expect(find.text('التالي: الرسم 10:00'), findsNothing);
    expect(find.text('تم التحديث الآن'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHome(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final dependencies = TestCubitDependencies(
    locale: locale,
    children: const [
      Child(
        id: 'preview-child',
        firstName: 'Amine',
        lastName: 'Benali',
        firstNameAr: 'أمين',
        lastNameAr: 'بن علي',
        className: 'Classe Soleil',
        classNameAr: 'قسم الشمس',
        attendanceStatus: ChildAttendanceStatus.present,
      ),
    ],
  );
  dependencies.authCubit.session = ParentSession(
    kindergartenName: locale.languageCode == 'ar'
        ? 'روضة الملائكة الصغار'
        : 'Les Petits Anges',
  );
  addTearDown(dependencies.close);

  await tester.pumpWidget(
    dependencies.wrap(
      MaterialApp(
        locale: locale,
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
        home: Scaffold(
          body: const HomeScreen(),
          bottomNavigationBar: NavigationBar(
            backgroundColor: Colors.white,
            elevation: 0,
            indicatorColor: Colors.transparent,
            selectedIndex: 0,
            destinations: [
              NavigationDestination(
                icon: const Icon(LucideIcons.home),
                label: locale.languageCode == 'ar' ? 'الرئيسية' : 'Accueil',
              ),
              NavigationDestination(
                icon: const Icon(LucideIcons.settings),
                label: locale.languageCode == 'ar' ? 'الإعدادات' : 'Paramètres',
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
