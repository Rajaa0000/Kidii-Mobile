import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/app_card.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/core/widgets/primary_button.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final children = context.watch<ChildrenCubit>().state;
    final child = children.selectedChild;
    final languageCode = Localizations.localeOf(context).languageCode;
    final tiles = [
      (
        l.attendance,
        l.attendanceSummary,
        LucideIcons.calendarCheck,
        AppColors.greenBg,
        '/home/attendance',
      ),
      (
        l.meals,
        l.mealDetails,
        LucideIcons.utensils,
        AppColors.amberBg,
        '/home/meals',
      ),
      (
        l.timetable,
        l.nextActivity,
        LucideIcons.calendarDays,
        AppColors.blueBg,
        '/home/timetable',
      ),
      (
        l.foodRestrictions,
        l.restrictionDetails,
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
              onRefresh: () => context.read<ChildrenCubit>().load(force: true),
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
                              l.kindergartenName,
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
                    ChildrenStatus.loaded => _AttendanceCard(
                      date: l.homeDate,
                      status: child?.attendanceStatus,
                    ),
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
                      for (final (label, subtitle, icon, color, route) in tiles)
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
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.gray,
                                ),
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
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l.kindergartenPhoneUnavailable)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.lastUpdated,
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
}

class _AttendanceCard extends StatelessWidget {
  const _AttendanceCard({required this.date, required this.status});

  final String date;
  final ChildAttendanceStatus? status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final presentation = _attendancePresentation(
      AppLocalizations.of(context),
      status,
    );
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
          if (presentation.message != null)
            Text(
              presentation.message!,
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

({
  String title,
  String? message,
  Color background,
  Color foreground,
  IconData icon,
})
_attendancePresentation(AppLocalizations l, ChildAttendanceStatus? status) {
  return switch (status) {
    ChildAttendanceStatus.present => (
      title: l.childStatusPresent,
      message: l.arrivalTime,
      background: AppColors.greenBg,
      foreground: AppColors.green,
      icon: LucideIcons.checkCircle,
    ),
    ChildAttendanceStatus.notArrived => (
      title: l.childStatusNotArrived,
      message: null,
      background: AppColors.mutedBg,
      foreground: AppColors.gray,
      icon: LucideIcons.clock3,
    ),
    ChildAttendanceStatus.absent => (
      title: l.childStatusAbsent,
      message: null,
      background: AppColors.redBg,
      foreground: AppColors.red,
      icon: LucideIcons.xCircle,
    ),
    null => (
      title: l.attendanceUnavailable,
      message: null,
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
