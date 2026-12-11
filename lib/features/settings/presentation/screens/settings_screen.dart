import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<SettingsReturnCubit>().state) {
        _consumeSettingsReturn();
      }
      if (mounted &&
          !context.read<DemoModeCubit>().state &&
          context.read<AuthCubit>().state != AuthStatus.signedOut &&
          context.read<AuthCubit>().state != AuthStatus.unknown) {
        unawaited(_loadProfile());
      }
    });
  }

  void _consumeSettingsReturn() {
    unawaited(context.read<SettingsReturnCubit>().consume());
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = context.watch<LocaleCubit>().state;
    final children = context.watch<ChildrenCubit>().state;
    final child = children.selectedChild;
    final languageCode = Localizations.localeOf(context).languageCode;
    final childrenCount = children.status == ChildrenStatus.loaded
        ? children.children.length
        : null;
    final session = context.watch<AuthCubit>().session;

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -72,
            right: -80,
            child: _BackgroundCircle(size: 210, color: Color(0x55FBC55C)),
          ),
          const Positioned(
            top: 400,
            left: -100,
            child: _BackgroundCircle(size: 200, color: Color(0x44F6B9A2)),
          ),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
              children: [
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            l.tabSettings,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ),
                      if (child != null)
                        Material(
                          color: Colors.white,
                          shape: const StadiumBorder(
                            side: BorderSide(color: AppColors.line),
                          ),
                          child: InkWell(
                            customBorder: const StadiumBorder(),
                            onTap: () => context.push('/children'),
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  InitialsAvatar(
                                    name: child.fullName,
                                    size: 32,
                                    colorSeed: child.fullName,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    child.firstNameFor(languageCode),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(LucideIcons.chevronDown, size: 16),
                                  const SizedBox(width: 4),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SettingsGroup(
                  rows: [
                    _SettingsRow(
                      icon: LucideIcons.phone,
                      title: l.settingsPhoneNumber,
                      trailing: Text(
                        session?.phoneNumber ?? '—',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: AppColors.gray,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (session?.email != null)
                      _SettingsRow(
                        icon: LucideIcons.mail,
                        title: l.settingsEmail,
                        trailing: Text(
                          session!.email!,
                          style: const TextStyle(
                            color: AppColors.gray,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    _SettingsRow(
                      icon: LucideIcons.userRound,
                      title: l.settingsChildren,
                      trailing: Text(
                        childrenCount?.toString() ?? '—',
                        style: const TextStyle(
                          color: AppColors.gray,
                          fontSize: 13,
                        ),
                      ),
                      onTap: () => context.push('/children'),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 6, bottom: 12),
                  child: Text(
                    l.settingsPhoneChangeHint,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.gray, fontSize: 12),
                  ),
                ),
                _SettingsGroup(
                  rows: [
                    _SettingsRow(
                      icon: LucideIcons.globe,
                      title: l.language,
                      trailing: Text(
                        locale.languageCode == 'ar'
                            ? l.languageArabic
                            : l.languageFrench,
                        style: const TextStyle(
                          color: AppColors.gray,
                          fontSize: 13,
                        ),
                      ),
                      showChevron: true,
                      onTap: () => _showLanguagePicker(context, locale),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsGroup(
                  rows: [
                    _SettingsRow(
                      icon: LucideIcons.phone,
                      title: l.callKindergarten,
                      showChevron: true,
                      onTap: () async {
                        final phone = context
                            .read<AuthCubit>()
                            .session
                            ?.kindergartenPhone;
                        if (phone == null || phone.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l.kindergartenPhoneUnavailable),
                            ),
                          );
                          return;
                        }
                        final launched = await launchUrl(
                          Uri(scheme: 'tel', path: phone),
                        );
                        if (!launched && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l.kindergartenPhoneUnavailable),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsGroup(
                  rows: [
                    _SettingsRow(
                      icon: LucideIcons.logOut,
                      title: l.logOut,
                      destructive: true,
                      onTap: () async {
                        try {
                          await context.read<AuthCubit>().logout();
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(errorText(l, error))),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l.appVersion('1.0'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.gray),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showLanguagePicker(BuildContext context, Locale locale) {
    final l = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(l.languageArabic),
              trailing: locale.languageCode == 'ar'
                  ? const Icon(LucideIcons.check, color: AppColors.sage)
                  : null,
              onTap: () {
                Navigator.pop(context);
                unawaited(_setLanguage('ar'));
              },
            ),
            ListTile(
              title: Text(l.languageFrench),
              trailing: locale.languageCode == 'fr'
                  ? const Icon(LucideIcons.check, color: AppColors.sage)
                  : null,
              onTap: () {
                Navigator.pop(context);
                unawaited(_setLanguage('fr'));
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setLanguage(String language) async {
    final isDemoMode = context.read<DemoModeCubit>().state;
    if (!isDemoMode) {
      try {
        await context.read<AuthRepository>().setLanguage(language);
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorText(AppLocalizations.of(context), error)),
            ),
          );
        }
        return;
      }
    }
    if (mounted) {
      await context.read<LocaleCubit>().setLocale(Locale(language));
    }
  }

  Future<void> _loadProfile() async {
    try {
      await context.read<AuthCubit>().loadProfile();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorText(AppLocalizations.of(context), error)),
          ),
        );
      }
    }
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.rows});

  final List<_SettingsRow> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(20),
    ),
    clipBehavior: Clip.antiAlias,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < rows.length; index++) ...[
          rows[index],
          if (index < rows.length - 1)
            const Divider(height: 1, thickness: 1, color: AppColors.line),
        ],
      ],
    ),
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.trailing,
    this.showChevron = false,
    this.destructive = false,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final Widget? trailing;
  final bool showChevron;
  final bool destructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.red : AppColors.gray;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 55,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, size: 22, color: color),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: destructive ? AppColors.red : AppColors.ink,
                    ),
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                if (showChevron) ...[
                  const SizedBox(width: 12),
                  Icon(
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? LucideIcons.chevronLeft
                        : LucideIcons.chevronRight,
                    size: 18,
                    color: AppColors.gray,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackgroundCircle extends StatelessWidget {
  const _BackgroundCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
