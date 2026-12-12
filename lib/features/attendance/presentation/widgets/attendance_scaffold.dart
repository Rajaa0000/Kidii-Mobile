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
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/logic/children_cubit.dart';
import 'package:kidiimobile/features/parent_data/data/parent_data_repository.dart';

class PresenceScreen extends StatefulWidget {
  const PresenceScreen({super.key});

  @override
  State<PresenceScreen> createState() => _PresenceScreenState();
}

class _PresenceScreenState extends State<PresenceScreen> {
  late DateTime _weekStart = _sundayOf(DateTime.now());
  DateTime _selectedDate = DateTime.now();
  Future<AttendanceWeek>? _weekRequest;
  String? _requestKey;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final child = context.watch<ChildrenCubit>().state.selectedChild;
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final weeks = _monthWeeks(now);
    if (!weeks.any((week) => _sameDay(week, _weekStart))) {
      _weekStart = weeks.last;
    }

    if (child != null) {
      final key = '${child.id}:${DateFormat('yyyy-MM-dd').format(_weekStart)}';
      if (key != _requestKey) {
        _requestKey = key;
        _weekRequest = _loadWeek(child, now);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: Text(l.attendance),
        backgroundColor: AppColors.cream,
        actions: [
          if (child != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: InkWell(
                key: const ValueKey('presence-child-picker'),
                onTap: () => context.go('/children', extra: '/home/attendance'),
                borderRadius: BorderRadius.circular(24),
                child: Row(
                  children: [
                    InitialsAvatar(
                      key: const ValueKey('presence-child-avatar'),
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
          : FutureBuilder<AttendanceWeek>(
              future: _weekRequest,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: ErrorCard(
                        error: snapshot.error!,
                        onRetry: () => setState(() => _requestKey = null),
                      ),
                    ),
                  );
                }
                final records = _visibleDays(snapshot.data!, monthStart, now);
                final selected = records.firstWhere(
                  (record) => _sameDay(record.date, _selectedDate),
                  orElse: () => records.last,
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
                  children: [
                    _weekHeader(l, weeks, locale),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _countCard(
                          records
                              .where(
                                (record) =>
                                    record.status ==
                                    ChildAttendanceStatus.present,
                              )
                              .length,
                          l.childStatusPresent,
                          AppColors.greenBg,
                          AppColors.green,
                        ),
                        const SizedBox(width: 10),
                        _countCard(
                          records
                              .where(
                                (record) =>
                                    record.status ==
                                    ChildAttendanceStatus.absent,
                              )
                              .length,
                          l.childStatusAbsent,
                          AppColors.redBg,
                          AppColors.red,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    for (final record in records) ...[
                      _attendanceCard(record, selected, locale, l),
                      const SizedBox(height: 9),
                    ],
                  ],
                );
              },
            ),
    );
  }

  Future<AttendanceWeek> _loadWeek(Child child, DateTime now) {
    if (context.read<DemoModeCubit>().state) {
      return Future.value(
        AttendanceWeek([
          AttendanceDay(
            date: DateTime(now.year, now.month, now.day),
            status: child.attendanceStatus ?? ChildAttendanceStatus.notMarked,
          ),
        ]),
      );
    }
    return context.read<ParentDataRepository>().fetchAttendance(
      child.id,
      _weekStart,
    );
  }

  Widget _weekHeader(AppLocalizations l, List<DateTime> weeks, String locale) {
    final index = weeks.indexWhere((week) => _sameDay(week, _weekStart));
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month);
    final monthToday = DateTime(now.year, now.month, now.day);
    final startCandidate = _weekStart.isBefore(monthStart)
        ? monthStart
        : _weekStart;
    final firstDay = startCandidate.isAfter(monthToday)
        ? monthToday
        : startCandidate;
    final endCandidate = _weekStart.add(const Duration(days: 6));
    final lastDay = endCandidate.isAfter(monthToday)
        ? monthToday
        : endCandidate;
    final range =
        '${DateFormat('d MMM', locale).format(firstDay)} – '
        '${DateFormat('d MMM yyyy', locale).format(lastDay)}';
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
              range,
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
      _selectedDate = week;
      _requestKey = null;
    });
  }

  Widget _countCard(int count, String label, Color bg, Color fg) => Expanded(
    child: AppCard(
      color: bg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      child: Row(
        children: [
          Text(
            '$count',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontWeight: FontWeight.w700, color: fg),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _attendanceCard(
    AttendanceDay record,
    AttendanceDay selected,
    String locale,
    AppLocalizations l,
  ) {
    final status = switch (record.status) {
      ChildAttendanceStatus.present => (
        l.childStatusPresent,
        AppColors.greenBg,
        AppColors.green,
        Icons.check_circle_outline,
      ),
      ChildAttendanceStatus.absent => (
        l.childStatusAbsent,
        AppColors.redBg,
        AppColors.red,
        Icons.cancel_outlined,
      ),
      ChildAttendanceStatus.notMarked => (
        l.childStatusNotMarked,
        AppColors.mutedBg,
        AppColors.gray,
        Icons.more_horiz,
      ),
    };
    final isSelected = _sameDay(record.date, selected.date);
    return InkWell(
      onTap: () => setState(() => _selectedDate = record.date),
      borderRadius: BorderRadius.circular(18),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 58,
              child: Column(
                children: [
                  Text(DateFormat('EEE', locale).format(record.date)),
                  Text(
                    '${record.date.day}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    key: ValueKey('attendance-status-${record.date}'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: status.$2,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status.$1,
                      style: TextStyle(
                        color: status.$3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (record.arrivalTime != null) ...[
                    const SizedBox(height: 6),
                    Text(l.homeArrivalTime(record.arrivalTime!)),
                  ],
                  if (record.departureTime != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      record.pickedUpBy == null
                          ? l.homeDepartureTime(record.departureTime!)
                          : l.homeDepartureBy(
                              record.departureTime!,
                              record.pickedUpBy!,
                            ),
                    ),
                  ],
                ],
              ),
            ),
            if (isSelected)
              Icon(Icons.check_circle, color: AppColors.sage, size: 20),
          ],
        ),
      ),
    );
  }

  List<AttendanceDay> _visibleDays(
    AttendanceWeek week,
    DateTime monthStart,
    DateTime now,
  ) {
    final lastDay = DateTime(now.year, now.month, now.day);
    return [
      for (var offset = 0; offset < 7; offset++)
        if (!_weekStart.add(Duration(days: offset)).isBefore(monthStart) &&
            !_weekStart.add(Duration(days: offset)).isAfter(lastDay))
          week.forDate(_weekStart.add(Duration(days: offset))) ??
              AttendanceDay(
                date: _weekStart.add(Duration(days: offset)),
                status: ChildAttendanceStatus.notMarked,
              ),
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

  static bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;
}
