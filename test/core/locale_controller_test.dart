import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/l10n/locale_controller.dart';

void main() {
  test('Arabic device -> Arabic, anything else -> French', () {
    expect(resolveInitial(const Locale('ar', 'DZ')), const Locale('ar'));
    expect(resolveInitial(const Locale('en')), const Locale('fr'));
    expect(resolveInitial(const Locale('fr')), const Locale('fr'));
  });
}
