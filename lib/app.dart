import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';
import 'package:kidiimobile/core/router/app_router.dart';
import 'package:kidiimobile/core/theme/app_theme.dart';

class KidiiApp extends ConsumerWidget {
  const KidiiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'Kidii',
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(locale),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
