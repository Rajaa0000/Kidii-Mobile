import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/home/presentation/screens/home_screen.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() {
  testWidgets('French home matches the reference copy without overflows',
      (tester) async {
    await _pumpHome(tester, const Locale('fr'));

    expect(find.text('Les Petits Anges'), findsOneWidget);
    expect(find.text('Mercredi 4 novembre'), findsOneWidget);
    expect(find.text('Présent'), findsOneWidget);
    expect(find.text('à 08:15'), findsOneWidget);
    expect(find.text('14 jours de présence ce mois'), findsOneWidget);
    expect(find.text('Aujourd’hui : couscous aux légumes'), findsOneWidget);
    expect(find.text('Prochain : dessin à 10:00'), findsOneWidget);
    expect(find.text('Cacahuètes, lait'), findsOneWidget);
    expect(find.text('Mis à jour à 10:32'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic home matches the reference copy without overflows',
      (tester) async {
    await _pumpHome(tester, const Locale('ar'));

    expect(find.text('روضة الملائكة الصغار'), findsOneWidget);
    expect(find.text('الأربعاء 4 نوفمبر'), findsOneWidget);
    expect(find.text('حاضر'), findsOneWidget);
    expect(find.text('الساعة 08:15'), findsOneWidget);
    expect(find.text('14 يوم حضور هذا الشهر'), findsOneWidget);
    expect(find.text('اليوم: كسكس بالخضار'), findsOneWidget);
    expect(find.text('التالي: الرسم 10:00'), findsOneWidget);
    expect(find.text('الفول السوداني، الحليب'), findsOneWidget);
    expect(find.text('آخر تحديث 10:32'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpHome(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        childrenProvider.overrideWith(
          (ref) async => [
            const Child(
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
        ),
      ],
      child: MaterialApp(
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
                icon: const Icon(LucideIcons.bell),
                label: locale.languageCode == 'ar' ? 'التنبيهات' : 'Alertes',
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
