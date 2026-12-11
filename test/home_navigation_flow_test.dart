import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/auth/application/providers/auth_providers.dart';

void main() {
  testWidgets('demo opens child picker and selected child opens French home',
      (tester) async {
    await _openDemo(tester, const Locale('fr'));

    expect(find.text('Qui souhaitez-vous voir ?'), findsOneWidget);
    expect(find.text('Amine Benali'), findsOneWidget);
    expect(find.text('Classe Soleil'), findsOneWidget);
    expect(find.text('Présent'), findsOneWidget);
    expect(find.text('Lina Benali'), findsOneWidget);
    expect(find.text('Classe Étoile'), findsOneWidget);
    expect(find.text('Pas encore arrivé'), findsOneWidget);
    expect(find.text('Yacine Benali'), findsOneWidget);
    expect(find.text('Classe Lune'), findsOneWidget);
    expect(find.text('Absent'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
          (widget) => widget is SizedBox && widget.height == 78),
      findsNWidgets(3),
    );
    for (final id in ['demo-amine', 'demo-lina', 'demo-yacine']) {
      expect(
        tester
            .getSize(find.byKey(ValueKey('attendance-status-pill-$id')))
            .height,
        32,
      );
    }

    await tester.tap(find.text('Amine Benali'));
    await tester.pumpAndSettle();

    expect(find.text('Mercredi 4 novembre'), findsOneWidget);
    expect(find.text('Présent'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Amine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lina Benali'));
    await tester.pumpAndSettle();
    expect(find.text('Pas encore arrivé'), findsOneWidget);
    expect(find.text('à 08:15'), findsNothing);

    await tester.tap(find.text('Lina'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yacine Benali'));
    await tester.pumpAndSettle();
    expect(find.text('Absent'), findsOneWidget);
    expect(find.text('à 08:15'), findsNothing);
  });

  testWidgets('Arabic child picker and home tiles do not overflow',
      (tester) async {
    await _openDemo(tester, const Locale('ar'));

    expect(find.text('من تريد أن تشاهد؟'), findsOneWidget);
    expect(find.text('أمين بن علي'), findsOneWidget);
    expect(find.text('قسم الشمس'), findsOneWidget);
    expect(find.text('لينة بن علي'), findsOneWidget);
    expect(find.text('قسم النجمة'), findsOneWidget);
    expect(find.text('ياسين بن علي'), findsOneWidget);
    expect(find.text('قسم القمر'), findsOneWidget);
    expect(find.text('حاضر'), findsOneWidget);
    expect(find.text('لم يصل بعد'), findsOneWidget);
    expect(find.text('غائب'), findsOneWidget);
    for (final id in ['demo-amine', 'demo-lina', 'demo-yacine']) {
      expect(
        tester
            .getSize(find.byKey(ValueKey('attendance-status-pill-$id')))
            .height,
        32,
      );
    }

    await tester.tap(find.text('أمين بن علي'));
    await tester.pumpAndSettle();

    expect(find.text('الأربعاء 4 نوفمبر'), findsOneWidget);
    expect(find.text('أمين'), findsOneWidget);
    expect(find.text('حاضر'), findsOneWidget);
    expect(find.text('14 يوم حضور هذا الشهر'), findsOneWidget);
    expect(find.text('التالي: الرسم 10:00'), findsOneWidget);
    expect(find.text('آخر تحديث 10:32'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<void> _openDemo(WidgetTester tester, Locale locale) async {
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      authControllerProvider.overrideWith(_SignedOutAuthController.new),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) => MaterialApp.router(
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
          routerConfig: ref.watch(routerProvider),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();

  final demoButton = locale.languageCode == 'ar'
      ? 'استكشف التطبيق (نسخة تجريبية)'
      : 'Découvrir l’application (démo)';
  expect(find.text(demoButton), findsOneWidget);
  await tester.tap(find.text(demoButton));
  await tester.pumpAndSettle();
}

class _SignedOutAuthController extends AuthController {
  @override
  AuthStatus build() => AuthStatus.signedOut;
}
