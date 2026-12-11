import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/storage/last_sync_cubit.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/app_card.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/home/data/home_summary.dart';
import 'package:kidiimobile/features/home/logic/home_cubit.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  Timer? _relativeTimeTimer;
  String? _homeChildId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _relativeTimeTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_refreshIfDue());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshIfDue());
    }
  }

  Future<void> _refreshIfDue() async {
    if (context.read<DemoModeCubit>().state) return;
    final sync = context.read<LastSyncCubit>();
    final children = context.read<ChildrenCubit>();
    if (sync.state.isLoading) await sync.load();
    if (!mounted) return;
    if (sync.shouldRefresh()) {
      await children.load(force: true);
      if (!mounted) return;
      final selectedChild = children.state.selectedChild;
      if (selectedChild != null) {
        await context.read<HomeCubit>().load(
          selectedChild.id,
          selectedChild.attendanceStatus,
        );
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _relativeTimeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final children = context.watch<ChildrenCubit>().state;
    final homeState = context.watch<HomeCubit>().state;
    final demoMode = context.watch<DemoModeCubit>().state;
    final session = context.watch<AuthCubit>().session;
    final syncState = context.watch<LastSyncCubit>().state;
    final lastSync = syncState.lastSyncedAt;
    final child = children.selectedChild;
    if (child?.id != _homeChildId) {
      _homeChildId = child?.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (child == null) {
          context.read<HomeCubit>().clear();
        } else {
          context.read<HomeCubit>().load(child.id, child.attendanceStatus);
        }
      });
    }
    final languageCode = Localizations.localeOf(context).languageCode;
    final lastUpdated = syncState.error != null
        ? l.errorGeneric
        : _lastUpdatedText(l, lastSync, languageCode);
    final tiles = [
      (
        l.attendance,
        LucideIcons.calendarCheck,
        AppColors.greenBg,
        '/home/attendance',
      ),
      (l.meals, LucideIcons.utensils, AppColors.amberBg, '/home/meals'),
      (
        l.timetable,
        LucideIcons.calendarDays,
        AppColors.blueBg,
        '/home/timetable',
      ),
      (
        l.foodRestrictions,
        LucideIcons.shieldAlert,
        AppColors.redBg,
        '/home/food-restrictions',
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -54,
            right: -44,
            child: _BackgroundCircle(size: 170, color: Color(0x55FBC55C)),
          ),
          const Positioned(
            top: 400,
            left: -52,
            child: _BackgroundCircle(size: 150, color: Color(0x44F6B9A2)),
          ),
          SafeArea(
            child: RefreshIndicator(
              onRefresh: _refreshAll,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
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
                                      name: child.fullNameFor(languageCode),
                                      size: 32,
                                      colorSeed: child.fullName,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      child.firstNameFor(languageCode),
                                      style: textTheme.bodyMedium,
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
                        const SizedBox(width: 8),
                        Expanded(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              demoMode
                                  ? l.kindergartenName
                                  : session?.kindergartenName ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.end,
                              style: textTheme.titleMedium,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  switch (children.status) {
                    ChildrenStatus.initial ||
                    ChildrenStatus.loading => const SizedBox(
                      height: 178,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                    ChildrenStatus.error => ErrorCard(
                      error: children.error!,
                      onRetry: () =>
                          context.read<ChildrenCubit>().load(force: true),
                    ),
                    ChildrenStatus.loaded => switch (homeState.status) {
                      HomeStatus.initial ||
                      HomeStatus.loading => const SizedBox(
                        height: 178,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      HomeStatus.error => ErrorCard(
                        error: homeState.error!,
                        onRetry: () {
                          if (child != null) {
                            context.read<HomeCubit>().load(
                              child.id,
                              child.attendanceStatus,
                            );
                          }
                        },
                      ),
                      HomeStatus.loaded => _AttendanceCard(
                        date: DateFormat(
                          'EEEE d MMMM',
                          languageCode,
                        ).format(DateTime.now()),
                        summary: homeState.summary!,
                      ),
                    },
                  },
                  const SizedBox(height: 16),
                  GridView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent: 116,
                        ),
                    children: [
                      for (final (label, icon, color, route) in tiles)
                        AppCard(
                          onTap: () => context.push(route),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 15,
                                backgroundColor: color,
                                child: Icon(
                                  icon,
                                  color: AppColors.ink,
                                  size: 16,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.titleSmall,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: l.callKindergarten,
                    icon: LucideIcons.phone,
                    outlined: true,
                    onPressed: _callKindergarten,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    lastUpdated,
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.gray),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshAll() async {
    final childrenCubit = context.read<ChildrenCubit>();
    await childrenCubit.load(force: true);
    if (!mounted) return;
    final child = childrenCubit.state.selectedChild;
    if (child != null) {
      await context.read<HomeCubit>().load(child.id, child.attendanceStatus);
    }
  }

  Future<void> _callKindergarten() async {
    final l = AppLocalizations.of(context);
    final phone = context.read<AuthCubit>().session?.kindergartenPhone;
    if (phone == null || phone.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.kindergartenPhoneUnavailable)));
      return;
    }
    final launched = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!launched && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.kindergartenPhoneUnavailable)));
    }
  }
}

String _lastUpdatedText(
  AppLocalizations l,
  DateTime? lastSync,
  String languageCode,
) {
  if (lastSync == null) return l.lastUpdated;
  final elapsed = DateTime.now().toUtc().difference(lastSync.toUtc());
  if (elapsed.inMinutes < 1) return l.dataUpdatedJustNow;
  if (elapsed.inMinutes < 60) {
    return l.dataUpdatedMinutesAgo(elapsed.inMinutes);
  }
  return l.dataUpdatedAt(
    DateFormat.Hm(languageCode).format(lastSync.toLocal()),
  );
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.date, required this.summary});

  final String date;
  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l = AppLocalizations.of(context);
    final presentation = _attendancePresentation(l, summary.status);
    return AppCard(
      color: presentation.background,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        children: [
          Text(
            date,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: presentation.foreground,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: presentation.foreground, width: 2.5),
            ),
            child: Icon(
              presentation.icon,
              color: presentation.foreground,
              size: 25,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            presentation.title,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: presentation.foreground,
            ),
          ),
          if (summary.arrivalTime != null)
            Text(
              l.homeArrivalTime(summary.arrivalTime!),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: presentation.foreground,
              ),
            ),
          if (summary.departureTime != null)
            Text(
              summary.pickedUpBy == null
                  ? l.homeDepartureTime(summary.departureTime!)
                  : l.homeDepartureBy(
                      summary.departureTime!,
                      summary.pickedUpBy!,
                    ),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: presentation.foreground,
              ),
            ),
          if (summary.meal != null)
            Text(
              l.homeMeal(summary.meal!),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: presentation.foreground,
              ),
            ),
        ],
      ),
    );
  }
}

({String title, Color background, Color foreground, IconData icon})
_attendancePresentation(AppLocalizations l, ChildAttendanceStatus? status) {
  return switch (status) {
    ChildAttendanceStatus.present => (
      title: l.childStatusPresent,
      background: AppColors.greenBg,
      foreground: AppColors.green,
      icon: LucideIcons.checkCircle,
    ),
    ChildAttendanceStatus.notMarked => (
      title: l.childStatusNotMarked,
      background: AppColors.mutedBg,
      foreground: AppColors.gray,
      icon: LucideIcons.clock3,
    ),
    ChildAttendanceStatus.absent => (
      title: l.childStatusAbsent,
      background: AppColors.redBg,
      foreground: AppColors.red,
      icon: LucideIcons.xCircle,
    ),
    null => (
      title: l.childStatusNotMarked,
      background: AppColors.mutedBg,
      foreground: AppColors.gray,
      icon: LucideIcons.clock3,
    ),
  };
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
