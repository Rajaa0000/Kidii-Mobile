import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/l10n/gen/app_localizations.dart';
import 'package:kidiimobile/core/theme/app_colors.dart';
import 'package:kidiimobile/core/widgets/app_card.dart';
import 'package:kidiimobile/core/widgets/initials_avatar.dart';
import 'package:kidiimobile/core/widgets/state_views.dart';
import 'package:kidiimobile/features/auth/logic/auth_cubit.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/parent_data/data/parent_data_repository.dart';

class MealsFeatureScreen extends StatelessWidget {
  const MealsFeatureScreen({super.key, required this.showMeals});

  final bool showMeals;

  @override
  Widget build(BuildContext context) =>
      showMeals ? const _MealsScreen() : const _TimetableScreen();
}

class _MealsScreen extends StatefulWidget {
  const _MealsScreen();

  @override
  State<_MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<_MealsScreen> {
  late DateTime _weekStart = _sundayOf(DateTime.now());
  Future<List<MealDay>>? _request;
  String? _requestKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final child = context.watch<ChildrenCubit>().state.selectedChild;
    final now = DateTime.now();
    final weeks = _monthWeeks(now);
    if (!weeks.any((week) => _sameDay(week, _weekStart))) {
      _weekStart = weeks.last;
    }
    if (child != null) {
      final key = '${child.id}:${DateFormat('yyyy-MM-dd').format(_weekStart)}';
      if (key != _requestKey) {
        _requestKey = key;
        _request = _loadMeals(child);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(l.meals),
        backgroundColor: AppColors.cream,
        actions: [
          if (child != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: InkWell(
                onTap: () => context.go('/children', extra: '/home/meals'),
                child: Row(
                  children: [
                    InitialsAvatar(
                      name: child.fullNameFor(locale),
                      size: 30,
                      colorSeed: child.fullName,
                    ),
                    const SizedBox(width: 6),
                    Text(child.firstNameFor(locale)),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: child == null
          ? EmptyState(icon: Icons.child_care, message: l.chooseChildTitle)
          : FutureBuilder<List<MealDay>>(
              future: _request,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ErrorCard(
                        error: snapshot.error!,
                        onRetry: () => setState(() => _requestKey = null),
                      ),
                    ),
                  );
                }
                final mealDays = snapshot.data ?? const <MealDay>[];
                final mealByDate = {
                  for (final day in mealDays) _dateKey(day.date): day,
                };
                final dates = _visibleDates(_weekStart, now);
                final enabledMeals = _enabledMealTypes(
                  context.read<AuthCubit>().session,
                  mealDays,
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                  children: [
                    _weekHeader(l, weeks, locale),
                    const SizedBox(height: 10),
                    for (final date in dates) ...[
                      _mealDayCard(
                        date,
                        mealByDate[_dateKey(date)],
                        enabledMeals,
                        locale,
                        l,
                        now,
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                );
              },
            ),
    );
  }

  Future<List<MealDay>> _loadMeals(Child child) async {
    if (context.read<DemoModeCubit>().state) return const [];
    return context.read<ParentDataRepository>().fetchMeals(
      child.id,
      _weekStart,
    );
  }

  Widget _weekHeader(AppLocalizations l, List<DateTime> weeks, String locale) {
    final index = weeks.indexWhere((week) => _sameDay(week, _weekStart));
    final today = DateTime.now();
    final monthStart = DateTime(today.year, today.month);
    final start = _weekStart.isBefore(monthStart) ? monthStart : _weekStart;
    final weekEnd = _weekStart.add(const Duration(days: 6));
    final end = weekEnd.isAfter(today) ? today : weekEnd;
    final label =
        '${DateFormat('d MMM', locale).format(start)} – '
        '${DateFormat('d MMM yyyy', locale).format(end)}';
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: l.previousWeek,
            onPressed: index <= 0 ? null : () => _selectWeek(weeks[index - 1]),
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          IconButton(
            tooltip: l.nextWeek,
            onPressed: index >= weeks.length - 1
                ? null
                : () => _selectWeek(weeks[index + 1]),
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  void _selectWeek(DateTime week) {
    setState(() {
      _weekStart = week;
      _requestKey = null;
    });
  }

  Widget _mealDayCard(
    DateTime date,
    MealDay? day,
    List<String> enabledMeals,
    String locale,
    AppLocalizations l,
    DateTime today,
  ) {
    final isToday = _sameDay(date, today);
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat('EEEE d MMMM', locale).format(date),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (isToday)
                Text(
                  l.today,
                  style: const TextStyle(
                    color: AppColors.sage,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (enabledMeals.isEmpty)
            Text(l.noMealsEnabled)
          else
            for (final type in enabledMeals)
              _mealRow(type, day?.meals[type], l),
        ],
      ),
    );
  }

  Widget _mealRow(String type, MealItem? meal, AppLocalizations l) {
    final label = switch (type) {
      'lunch' => l.mealLunch,
      'dinner' => l.mealDinner,
      _ => l.mealBreakfast,
    };
    final status = switch (meal?.status?.toLowerCase()) {
      'ate' || 'eaten' || 'consumed' => l.mealAte,
      'did_not_eat' || 'not_eaten' => l.mealDidNotEat,
      'absent' => l.childStatusAbsent,
      _ => l.mealNotRecorded,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              [
                if (meal?.name != null && meal!.name!.isNotEmpty) meal.name!,
                status,
              ].join(' · '),
            ),
          ),
        ],
      ),
    );
  }

  static List<String> _enabledMealTypes(
    ParentSession? session,
    List<MealDay> days,
  ) {
    final types = <String>[
      if (session?.lunch == true) 'lunch',
      if (session?.dinner == true) 'dinner',
      if (session?.breakfast == true) 'breakfast',
    ];
    if (types.isNotEmpty) return types;
    final fromRecords = days.expand((day) => day.meals.keys).toSet();
    return [
      for (final type in const ['lunch', 'dinner', 'breakfast'])
        if (fromRecords.contains(type)) type,
    ];
  }

  static List<DateTime> _visibleDates(DateTime weekStart, DateTime now) {
    final monthStart = DateTime(now.year, now.month);
    final lastDay = DateTime(now.year, now.month, now.day);
    return [
      for (var offset = 0; offset < 7; offset++)
        if (!weekStart.add(Duration(days: offset)).isBefore(monthStart) &&
            !weekStart.add(Duration(days: offset)).isAfter(lastDay))
          weekStart.add(Duration(days: offset)),
    ];
  }

  static List<DateTime> _monthWeeks(DateTime now) {
    final first = _sundayOf(DateTime(now.year, now.month));
    final last = _sundayOf(DateTime(now.year, now.month, now.day));
    return [
      for (
        var week = first;
        !week.isAfter(last);
        week = week.add(const Duration(days: 7))
      )
        week,
    ];
  }

  static DateTime _sundayOf(DateTime date) =>
      DateTime(date.year, date.month, date.day - date.weekday % 7);
}

class _TimetableScreen extends StatefulWidget {
  const _TimetableScreen();

  @override
  State<_TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<_TimetableScreen> {
  Future<List<TimetableEntry>>? _request;
  String? _childId;
  late int _selectedWeekday = DateTime.now().weekday % 7;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final child = context.watch<ChildrenCubit>().state.selectedChild;
    final workDays =
        context.watch<AuthCubit>().session?.workDays ?? const <int>{};
    final workingDays = _workingWeekdays(workDays);
    final selectedWeekday = workingDays.contains(_selectedWeekday)
        ? _selectedWeekday
        : workingDays.first;
    if (child != null && child.id != _childId) {
      _childId = child.id;
      _request = _loadTimetable(child);
    }
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(l.timetable),
        backgroundColor: AppColors.cream,
        actions: [
          if (child != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: InkWell(
                onTap: () => context.go('/children', extra: '/home/timetable'),
                child: Row(
                  children: [
                    InitialsAvatar(
                      name: child.fullNameFor(locale),
                      size: 30,
                      colorSeed: child.fullName,
                    ),
                    const SizedBox(width: 6),
                    Text(child.firstNameFor(locale)),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: child == null
          ? EmptyState(icon: Icons.child_care, message: l.chooseChildTitle)
          : FutureBuilder<List<TimetableEntry>>(
              future: _request,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: ErrorCard(
                        error: snapshot.error!,
                        onRetry: () {
                          final currentChild = context
                              .read<ChildrenCubit>()
                              .state
                              .selectedChild;
                          setState(() {
                            _request = currentChild == null
                                ? null
                                : _loadTimetable(currentChild);
                          });
                        },
                      ),
                    ),
                  );
                }
                final entries = snapshot.data ?? const <TimetableEntry>[];
                final dayEntries = entries
                    .where((entry) => entry.weekday == selectedWeekday)
                    .toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                  children: [
                    Row(
                      children: [
                        for (final day in workingDays)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: TextButton(
                                onPressed: () =>
                                    setState(() => _selectedWeekday = day),
                                style: TextButton.styleFrom(
                                  backgroundColor: day == selectedWeekday
                                      ? AppColors.sage
                                      : Colors.white,
                                  foregroundColor: day == selectedWeekday
                                      ? Colors.white
                                      : AppColors.ink,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                ),
                                child: Text(
                                  _weekdayLabel(locale, day),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (dayEntries.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: EmptyState(
                          icon: Icons.event_busy,
                          message: l.noActivities,
                        ),
                      )
                    else
                      for (final entry in dayEntries) ...[
                        _activityCard(entry, l),
                        const SizedBox(height: 10),
                      ],
                  ],
                );
              },
            ),
    );
  }

  Future<List<TimetableEntry>> _loadTimetable(Child child) async {
    if (context.read<DemoModeCubit>().state) return const [];
    return context.read<ParentDataRepository>().fetchTimetable(child.id);
  }

  Widget _activityCard(TimetableEntry entry, AppLocalizations l) {
    final isNow = entry.isCurrent(DateTime.now());
    return AppCard(
      color: isNow ? AppColors.sage.withValues(alpha: 0.13) : Colors.white,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 102,
            child: Text(
              '${entry.startTime} – ${entry.endTime}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              entry.activity,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
          if (isNow)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l.now,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  static List<int> _workingWeekdays(Set<int> workDays) {
    if (workDays.isEmpty) {
      return List<int>.generate(7, (day) => day);
    }
    return [
      for (var day = 0; day < 7; day++)
        if (workDays.contains(day)) day,
    ];
  }

  static String _weekdayLabel(String locale, int weekday) =>
      DateFormat.E(locale).format(DateTime(2024, 1, 7 + weekday));
}

String _dateKey(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
bool _sameDay(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
