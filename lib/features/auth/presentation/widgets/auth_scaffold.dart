import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shared frame for welcome, login, sign up and code: cream page, two soft circles, 24 px padding,
/// language pill at the top (and a back button when [showBack] is true).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child, this.showBack = false});
  final Widget child;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;
    return Scaffold(
      body: Stack(
        children: [
          const PositionedDirectional(
            top: -80,
            end: -80,
            child: _Blob(AppColors.yellow, 220),
          ),
          const PositionedDirectional(
            top: 400,
            start: -100,
            child: _Blob(AppColors.peach, 200),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (showBack)
                        Material(
                          color: Colors.white,
                          shape: const CircleBorder(
                            side: BorderSide(color: AppColors.line, width: 1.5),
                          ),
                          child: IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: const BackButtonIcon(),
                          ),
                        ),
                      const Spacer(),
                      PopupMenuButton<String>(
                        onSelected: (code) =>
                            context.read<LocaleCubit>().setLocale(Locale(code)),
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'fr', child: Text('Français')),
                          PopupMenuItem(value: 'ar', child: Text('العربية')),
                        ],
                        child: Container(
                          height: 44,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: AppColors.line,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                locale.languageCode == 'ar' ? 'العربية' : 'FR',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(LucideIcons.chevronDown, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob(this.color, this.size);
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color.withValues(alpha: 0.3),
    ),
  );
}
