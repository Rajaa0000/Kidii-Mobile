import 'package:flutter/material.dart';

/// The Kidii logo (blocks + wordmark). File: assets/images/logo.png, declared in pubspec.yaml.
class KidiiLogo extends StatelessWidget {
  const KidiiLogo({super.key, this.width = 200});
  final double width;

  @override
  Widget build(BuildContext context) => Image.asset('assets/images/logo.png', width: width, semanticLabel: 'Kidii');
}
