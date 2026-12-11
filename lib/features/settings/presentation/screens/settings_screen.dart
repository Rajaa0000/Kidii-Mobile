import 'package:flutter/material.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/device/notification_permission_cubit.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/l10n/locale_cubit.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && context.read<SettingsReturnCubit>().state) {
        _consumeSettingsReturn();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(context.read<NotificationPermissionCubit>().refresh());
      if (context.read<SettingsReturnCubit>().state) {
        _consumeSettingsReturn();
      }
    }
  }

  Future<void> _prepareSettingsReturn() async {
    await context.read<SettingsReturnCubit>().prepare(
      demoMode: context.read<DemoModeCubit>().state,
    );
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
    final notifications = context.watch<NotificationPermissionCubit>().state;
    final notificationStatus = switch (notifications.status) {
      NotificationPermissionStatus.loaded => Text(
        notifications.granted!
            ? l.notificationsEnabled
            : l.notificationsDisabled,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.gray),
      ),
      NotificationPermissionStatus.loading => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      NotificationPermissionStatus.error => Text(
        l.errorGeneric,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: AppColors.gray),
      ),
    };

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
                      trailing: const Text(
                        '+213 55 12 34 56',
                        textDirection: TextDirection.ltr,
                        style: TextStyle(color: AppColors.gray, fontSize: 13),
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
                    _SettingsRow(
                      icon: LucideIcons.bell,
                      title: l.notifications,
                      trailing: notificationStatus,
                      showChevron: true,
                      onTap: () async {
                        final service = context.read<PermissionsService>();
                        final permissionCubit =
                            context.read<NotificationPermissionCubit>();
                        if (await service.notificationsGranted()) {
                          await _prepareSettingsReturn();
                          if (!await service.openSettings()) {
                            _consumeSettingsReturn();
                          }
                        } else if (!await service.requestNotifications()) {
                          await _prepareSettingsReturn();
                          if (!await service.openSettings()) {
                            _consumeSettingsReturn();
                          }
                        }
                        if (!mounted) return;
                        await permissionCubit.refresh();
                      },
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
                        final launched = await launchUrl(
                          Uri(scheme: 'tel', path: '+21355123456'),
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
                      onTap: () => context.read<AuthCubit>().logout(),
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
                context.read<LocaleCubit>().setLocale(const Locale('ar'));
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: Text(l.languageFrench),
              trailing: locale.languageCode == 'fr'
                  ? const Icon(LucideIcons.check, color: AppColors.sage)
                  : null,
              onTap: () {
                context.read<LocaleCubit>().setLocale(const Locale('fr'));
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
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
