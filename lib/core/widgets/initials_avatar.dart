import 'package:flutter/material.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';

/// No photos in v1: a circle with the initials, colour chosen from the name.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.colorSeed,
  });
  final String name;
  final double size;
  final String? colorSeed;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isEmpty ? '' : w[0])
        .join();
    final seed = colorSeed ?? name;
    final color = AppColors.avatars[
        seed.runes.fold<int>(0, (s, c) => s + c) % AppColors.avatars.length];
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(initials,
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: size * 0.4)),
    );
  }
}
