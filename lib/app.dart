import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/di/app_dependencies.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/theme/app_theme.dart';

class KidiiApp extends StatefulWidget {
  const KidiiApp({super.key});

  @override
  State<KidiiApp> createState() => _KidiiAppState();
}

class _KidiiAppState extends State<KidiiApp> {
  final _dependencies = AppDependencies();

  @override
  void dispose() {
    unawaited(_dependencies.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: _dependencies.repositoryProviders,
    child: MultiBlocProvider(
      providers: _dependencies.blocProviders,
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) => MaterialApp.router(
          title: 'Kidii',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(locale),
          routerConfig: _dependencies.router,
        ),
      ),
    ),
  );
}
