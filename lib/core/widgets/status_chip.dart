import 'package:flutter/material.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

enum ChipKind {
  notArrived,
  arrived,
  absent,
  pickedUp,
  ate,
  didntEat,
  notRecorded,
  kindergarten,
  homemade,
  allergy,
  cannotEat
}

/// Status is always icon + text + colour, never colour alone.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.kind, required this.label});
  final ChipKind kind;
  final String label;

  static const _style = {
    ChipKind.notArrived: (
      LucideIcons.clock,
      Color(0xFF4B5563),
      AppColors.mutedBg
    ),
    ChipKind.arrived: (
      LucideIcons.checkCircle2,
      AppColors.green,
      AppColors.greenBg
    ),
    ChipKind.absent: (LucideIcons.xCircle, AppColors.red, AppColors.redBg),
    ChipKind.pickedUp: (LucideIcons.logOut, AppColors.blue, AppColors.blueBg),
    ChipKind.ate: (LucideIcons.check, AppColors.green, AppColors.greenBg),
    ChipKind.didntEat: (
      LucideIcons.minusCircle,
      AppColors.amber,
      AppColors.amberBg
    ),
    ChipKind.notRecorded: (
      LucideIcons.minus,
      Color(0xFF4B5563),
      AppColors.mutedBg
    ),
    ChipKind.kindergarten: (
      LucideIcons.chefHat,
      AppColors.teal,
      AppColors.tealBg
    ),
    ChipKind.homemade: (
      LucideIcons.sandwich,
      Color(0xFF4B5563),
      AppColors.mutedBg
    ),
    ChipKind.allergy: (
      LucideIcons.alertTriangle,
      AppColors.red,
      AppColors.redBg
    ),
    ChipKind.cannotEat: (LucideIcons.ban, Color(0xFF374151), Color(0xFFE5E7EB)),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, fg, bg) = _style[kind]!;
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration:
          BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 16, color: fg),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
                color: fg, fontSize: 12, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
