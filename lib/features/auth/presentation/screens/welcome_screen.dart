import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/storage/welcome_seen_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/kidii_logo.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// First page before an account exists, and where the user lands again after logging out.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<WelcomeSeenCubit>().markSeen());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final benefits = [
      (LucideIcons.clock, AppColors.amberBg, l.benefit1),
      (LucideIcons.utensils, const Color(0xFFFBD5C6), l.benefit2),
      (LucideIcons.bell, AppColors.sageSoft, l.benefit3),
    ];
    return AuthScaffold(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 24),
                  const Center(child: KidiiLogo(width: 300)),
                  const SizedBox(height: 24),
                  Text(
                    l.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: t.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.welcomeSubtitle,
                    textAlign: TextAlign.center,
                    style: t.bodyLarge?.copyWith(color: AppColors.gray),
                  ),
                  const SizedBox(height: 28),
                  for (final (icon, bg, label) in benefits)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: bg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(icon, size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              label,
                              style: t.titleMedium?.copyWith(fontSize: 15),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Spacer(),
                  PrimaryButton(
                    label: l.createAccount,
                    onPressed: () => context.push('/signup'),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    label: l.logIn,
                    outlined: true,
                    onPressed: () => context.push('/login'),
                  ),
                  if (kDebugMode) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () =>
                          context.read<AuthCubit>().enterDemoMode(),
                      child: Text(l.exploreDemo),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Text(
                    l.freeForParents,
                    textAlign: TextAlign.center,
                    style: t.bodySmall?.copyWith(color: AppColors.gray),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
