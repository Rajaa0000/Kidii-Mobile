import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

Locale resolveInitial(Locale device) =>
    device.languageCode == 'ar' ? const Locale('ar') : const Locale('fr');

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit({Locale? initialLocale})
    : super(
        initialLocale ??
            resolveInitial(WidgetsBinding.instance.platformDispatcher.locale),
      ) {
    unawaited(_load());
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(StorageKeys.locale);
    if (saved != null && !isClosed) emit(Locale(saved));
  }

  Future<void> setLocale(Locale locale) async {
    emit(locale);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(StorageKeys.locale, locale.languageCode);
  }
}
