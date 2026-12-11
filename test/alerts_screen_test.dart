import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/features/alerts/application/providers/alerts_providers.dart';
import 'package:kidiimobile/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';

void main() {
  testWidgets('French alerts are grouped and mark-all clears unread styling',
      (tester) async {
    final container = await _pumpAlerts(tester, const Locale('fr'));

    expect(find.text('Alertes'), findsOneWidget);
    expect(find.text('Aujourd’hui'), findsOneWidget);
    expect(find.text('Hier'), findsOneWidget);
    expect(find.text('Plus tôt'), findsOneWidget);
    expect(find.text('Amine est arrivé à 08:15'), findsOneWidget);
    expect(find.text('Amine a été récupéré par Karim à 16:30'), findsOneWidget);
    expect(find.text('Hors liste'), findsNothing);
    expect(find.text('Lun'), findsOneWidget);

    var row = tester.widget<Container>(
      find.byKey(const ValueKey('alert-row-arrival')),
    );
    expect((row.decoration! as BoxDecoration).color, const Color(0xFFF0F6FF));

    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();

    expect(find.text('Tout marquer comme lu'), findsNothing);
    row = tester.widget<Container>(
      find.byKey(const ValueKey('alert-row-arrival')),
    );
    expect((row.decoration! as BoxDecoration).color, Colors.white);

    expect(container.read(unreadAlertsCountProvider('demo-child')), 0);
    expect(container.read(unreadAlertsCountProvider('demo-yacine')), 2);

    container.read(selectedChildIdProvider.notifier).state = 'demo-yacine';
    await tester.pumpAndSettle();
    expect(find.text('Yacine est arrivé à 08:15'), findsOneWidget);
    expect(find.text('Tout marquer comme lu'), findsOneWidget);

    await tester.tap(find.text('Tout marquer comme lu'));
    await tester.pumpAndSettle();
    expect(container.read(unreadAlertsCountProvider('demo-yacine')), 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic alerts use localized copy and render without overflow',
      (tester) async {
    await _pumpAlerts(tester, const Locale('ar'));

    expect(find.text('التنبيهات'), findsOneWidget);
    expect(find.text('اليوم'), findsOneWidget);
    expect(find.text('أمس'), findsOneWidget);
    expect(find.text('أقدم'), findsOneWidget);
    expect(find.text('وصل أمين الساعة 08:15'), findsOneWidget);
    expect(find.text('استلمت فاطمة أمين الساعة 16:30'), findsOneWidget);
    expect(find.text('استلم كريم أمين الساعة 16:30'), findsOneWidget);
    expect(find.text('خارج القائمة'), findsNothing);
    expect(find.text('الاثنين'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Future<ProviderContainer> _pumpAlerts(
  WidgetTester tester,
  Locale locale,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final container = ProviderContainer(
    overrides: [
      demoModeProvider.overrideWith((ref) => true),
      localeProvider.overrideWith(() => _TestLocaleController(locale)),
      childrenProvider.overrideWith(
        (ref) async => const [
          Child(
            id: 'demo-child',
            firstName: 'Amine',
            lastName: 'Benali',
            firstNameAr: 'أمين',
            lastNameAr: 'بن علي',
            className: 'Classe Soleil',
          ),
          Child(
            id: 'demo-yacine',
            firstName: 'Yacine',
            lastName: 'Benali',
            firstNameAr: 'ياسين',
            lastNameAr: 'بن علي',
            className: 'Classe Lune',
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
      child: _AlertsApp(locale: locale),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

class _AlertsApp extends StatelessWidget {
  const _AlertsApp({required this.locale});

  final Locale locale;

  @override
  Widget build(BuildContext context) => MaterialApp(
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
        home: const AlertsScreen(),
      );
}

class _TestLocaleController extends LocaleController {
  _TestLocaleController(this.initialLocale);

  final Locale initialLocale;

  @override
  Locale build() => initialLocale;
}
