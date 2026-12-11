import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/constants/storage_keys.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Specification: Arabic if the device language is Arabic, otherwise French.
Locale resolveInitial(Locale device) => device.languageCode == 'ar' ? const Locale('ar') : const Locale('fr');

class LocaleController extends Notifier<Locale> {
    @override
  Locale build() {
    _load();
    return resolveInitial(WidgetsBinding.instance.platformDispatcher.locale);
  }

  Future<void> _load() async {
    final saved = (await SharedPreferences.getInstance()).getString(StorageKeys.locale);
    if (saved != null) state = Locale(saved);
  }

  Future<void> set(Locale locale) async {
    state = locale;
    await (await SharedPreferences.getInstance()).setString(StorageKeys.locale, locale.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale>(LocaleController.new);
