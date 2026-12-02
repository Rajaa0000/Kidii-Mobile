import 'package:flutter/material.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/kidii_logo.dart';

/// Shown while the saved session is checked (usually under two seconds), then the router redirects.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            KidiiLogo(width: 280),
            SizedBox(height: 40),
            SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.sage)),
          ]),
        ),
      );
}
