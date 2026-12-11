import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/features/alerts/application/providers/alerts_providers.dart';
import 'package:kidiimobile/features/children/application/providers/children_providers.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final child = ref.watch(selectedChildProvider);
    final demoMode = ref.watch(demoModeProvider);
    final unreadCount =
        child == null ? 0 : ref.watch(unreadAlertsCountProvider(child.id));
    final granted =
        ref.watch(notificationPermissionProvider).valueOrNull ?? true;
    final languageCode = Localizations.localeOf(context).languageCode;
    final alerts = demoMode && child != null
        ? _demoAlerts(l, child.firstNameFor(languageCode))
        : const <_AlertEntry>[];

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
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              l.tabAlerts,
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
                                    const Icon(
                                      LucideIcons.chevronDown,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (demoMode && unreadCount > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          minimumSize: Size.zero,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: AppColors.sage,
                        ),
                        onPressed: () {
                          if (child != null) {
                            ref
                                .read(unreadAlertsCountProvider(child.id)
                                    .notifier)
                                .state = 0;
                          }
                        },
                        child: Text(
                          l.alertsMarkAllRead,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppColors.sage,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ),
                  ),
                if (!granted)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: _NotificationsPermissionCard(
                      onEnable: () async {
                        final service = ref.read(permissionsProvider);
                        if (!await service.requestNotifications()) {
                          await service.openSettings();
                        }
                        ref.invalidate(notificationPermissionProvider);
                      },
                    ),
                  ),
                if (alerts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
                    child: Text(
                      l.alertsEmpty,
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.gray),
                    ),
                  )
                else ...[
                  _AlertSectionTitle(title: l.alertsToday),
                  _AlertRow(
                    alert: alerts[0],
                    l: l,
                    unread: unreadCount > 0,
                  ),
                  _AlertSectionTitle(title: l.alertsYesterday),
                  _AlertRow(alert: alerts[1], l: l),
                  _AlertRow(alert: alerts[2], l: l),
                  _AlertSectionTitle(title: l.alertsEarlier),
                  _AlertRow(alert: alerts[3], l: l),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationsPermissionCard extends StatelessWidget {
  const _NotificationsPermissionCard({required this.onEnable});

  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.amberBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Text(l.notificationsOff),
          const SizedBox(height: 8),
          FilledButton(onPressed: onEnable, child: Text(l.turnOn)),
        ],
      ),
    );
  }
}

class _AlertSectionTitle extends StatelessWidget {
  const _AlertSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 32,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.gray,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ),
      );
}

class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.alert,
    required this.l,
    this.unread = false,
  });

  final _AlertEntry alert;
  final AppLocalizations l;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final presentation = _alertPresentation(alert.kind);
    return Container(
      key: ValueKey('alert-row-${alert.id}'),
      decoration: BoxDecoration(
        color: unread ? const Color(0xFFF0F6FF) : Colors.white,
        border: const Border(
          bottom: BorderSide(color: AppColors.line),
        ),
      ),
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: presentation.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              presentation.icon,
              color: presentation.foreground,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alert.title(l),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            alert.timeLabel(l),
            textDirection: TextDirection.ltr,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.gray,
                  fontSize: 12,
                ),
          ),
          if (unread) ...[
            const SizedBox(width: 6),
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.blue,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 8, height: 8),
            ),
          ],
        ],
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

enum _AlertKind { arrival, pickup, absent }

enum _AlertTime { exact, monday }

class _AlertEntry {
  const _AlertEntry({
    required this.id,
    required this.kind,
    required this.time,
    required this.timeType,
    required this.title,
  });

  final String id;
  final _AlertKind kind;
  final String time;
  final _AlertTime timeType;
  final String Function(AppLocalizations) title;

  String timeLabel(AppLocalizations l) =>
      timeType == _AlertTime.monday ? l.alertMonday : time;
}

List<_AlertEntry> _demoAlerts(AppLocalizations l, String childName) => [
      _AlertEntry(
        id: 'arrival',
        kind: _AlertKind.arrival,
        time: '08:15',
        timeType: _AlertTime.exact,
        title: (l) => l.alertArrival(childName, '08:15'),
      ),
      _AlertEntry(
        id: 'pickup-fatima',
        kind: _AlertKind.pickup,
        time: '16:30',
        timeType: _AlertTime.exact,
        title: (l) => l.alertPickupFatima(childName, '16:30'),
      ),
      _AlertEntry(
        id: 'pickup-karim',
        kind: _AlertKind.pickup,
        time: '16:30',
        timeType: _AlertTime.exact,
        title: (l) => l.alertPickupKarim(childName, '16:30'),
      ),
      _AlertEntry(
        id: 'absent',
        kind: _AlertKind.absent,
        time: '',
        timeType: _AlertTime.monday,
        title: (l) => l.alertMarkedAbsent(childName),
      ),
    ];

({
  Color background,
  Color foreground,
  IconData icon,
}) _alertPresentation(_AlertKind kind) {
  return switch (kind) {
    _AlertKind.arrival => (
        background: AppColors.greenBg,
        foreground: AppColors.green,
        icon: LucideIcons.checkCircle,
      ),
    _AlertKind.pickup => (
        background: AppColors.blueBg,
        foreground: AppColors.blue,
        icon: LucideIcons.logOut,
      ),
    _AlertKind.absent => (
        background: AppColors.redBg,
        foreground: AppColors.red,
        icon: LucideIcons.xCircle,
      ),
  };
}
