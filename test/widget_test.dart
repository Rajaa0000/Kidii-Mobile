import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/core/widgets/kidii_logo.dart';
import 'package:kidiimobile/features/splash/splash_screen.dart';

void main() {
  testWidgets('splash screen shows the Kidii logo', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SplashScreen()));
    expect(find.byType(KidiiLogo), findsOneWidget);
  });
}
