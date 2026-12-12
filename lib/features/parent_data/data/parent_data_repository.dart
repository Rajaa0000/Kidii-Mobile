import 'package:dio/dio.dart';
import 'package:intl/intl.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';

class AttendanceDay {
  const AttendanceDay({
    required this.date,
    required this.status,
    this.arrivalTime,
    this.departureTime,
    this.pickedUpBy,
  });

  final DateTime date;
  final ChildAttendanceStatus status;
  final String? arrivalTime;
  final String? departureTime;
  final String? pickedUpBy;
}

class AttendanceWeek {
  const AttendanceWeek(this.days);

  final List<AttendanceDay> days;

  int get presentCount =>
      days.where((day) => day.status == ChildAttendanceStatus.present).length;
  int get absentCount =>
      days.where((day) => day.status == ChildAttendanceStatus.absent).length;

  AttendanceDay? forDate(DateTime date) {
    for (final day in days) {
      if (_isSameDate(day.date, date)) return day;
    }
    return null;
  }
}

class MealItem {
  const MealItem({this.name, this.status, this.source});

  final String? name;
  final String? status;
  final String? source;
}

class MealDay {
  const MealDay({required this.date, required this.meals});

  final DateTime date;
  final Map<String, MealItem> meals;
}

class TimetableEntry {
  const TimetableEntry({
    required this.weekday,
    required this.startTime,
    required this.endTime,
    required this.activity,
  });

  final int weekday;
  final String startTime;
  final String endTime;
  final String activity;

  bool isCurrent(DateTime now) {
    final start = _parseMinutes(startTime);
    final end = _parseMinutes(endTime);
    final current = now.hour * 60 + now.minute;
    return weekday == now.weekday % 7 &&
        start != null &&
        end != null &&
        current >= start &&
        current < end;
  }
}

class ParentDataRepository {
  ParentDataRepository(this._dio);

  final Dio _dio;
  final Map<String, List<TimetableEntry>> _timetableCache = {};
  final Map<String, String> _timetableEtags = {};

  Future<AttendanceWeek> fetchAttendance(
    String childId,
    DateTime weekStart,
  ) async {
    final response = await _dio.get(
      ApiEndpoints.childAttendance(childId),
      queryParameters: {'week_start': _dateKey(weekStart)},
    );
    final rows = _records(response.data, const [
      'days',
      'attendance',
      'records',
    ]);
    final days = <AttendanceDay>[];
    for (final row in rows) {
      final date = _parseDate(row['date'] ?? row['day']);
      if (date == null) continue;
      days.add(
        AttendanceDay(
          date: date,
          status: _attendanceStatus(row['status']),
          arrivalTime: _time(
            row['arrival_time'] ?? row['arrived_at'] ?? row['arrival'],
          ),
          departureTime: _time(
            row['departure_time'] ?? row['departed_at'] ?? row['departure'],
          ),
          pickedUpBy: row['picked_up_by']?.toString(),
        ),
      );
    }
    return AttendanceWeek(days);
  }

  Future<List<MealDay>> fetchMeals(String childId, DateTime weekStart) async {
    final response = await _dio.get(
      ApiEndpoints.childMeals(childId),
      queryParameters: {'week_start': _dateKey(weekStart)},
    );
    final rows = _records(response.data, const ['days', 'meals', 'records']);
    final byDate = <String, Map<String, MealItem>>{};
    for (final row in rows) {
      final date = _parseDate(row['date'] ?? row['day']);
      if (date == null) continue;
      final dateKey = _dateKey(date);
      final meals = byDate.putIfAbsent(dateKey, () => {});
      final mealCollection = row['meals'];
      if (mealCollection is List) {
        for (final item in mealCollection.whereType<Map<String, dynamic>>()) {
          _addMeal(meals, item['type'] ?? item['meal_type'], item);
        }
      } else if (mealCollection is Map<String, dynamic>) {
        mealCollection.forEach((type, value) {
          _addMeal(meals, type, value);
        });
      } else if (row['meal_type'] != null) {
        _addMeal(meals, row['meal_type'], row);
      }
    }
    return byDate.entries
        .map(
          (entry) => MealDay(
            date: DateTime.parse(entry.key),
            meals: Map.unmodifiable(entry.value),
          ),
        )
        .toList(growable: false)
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<TimetableEntry>> fetchTimetable(String childId) async {
    final etag = _timetableEtags[childId];
    final response = await _dio.get(
      ApiEndpoints.childTimetable(childId),
      options: Options(
        headers: {if (etag != null) 'If-None-Match': etag},
        validateStatus: (status) => status != null && status < 500,
      ),
    );
    if (response.statusCode == 304) {
      final cached = _timetableCache[childId];
      if (cached == null) {
        throw StateError('Timetable returned 304 without a cached version.');
      }
      return cached;
    }
    var rows = _records(response.data, const [
      'timetable',
      'schedule',
      'activities',
      'entries',
    ]);
    if (rows.isEmpty) {
      Object? payload = response.data;
      if (payload is Map<String, dynamic> && payload['data'] is Map<String, dynamic>) {
        payload = payload['data'];
      }
      if (payload is Map<String, dynamic>) {
        final days = payload['days'];
        if (days is Map) {
          final flattened = <Map<String, dynamic>>[];
          days.forEach((dayKey, value) {
            if (value is! List) return;
            final weekday = int.tryParse(dayKey.toString());
            if (weekday == null) return;
            for (final item in value.whereType<Map<String, dynamic>>()) {
              flattened.add({...item, 'weekday': weekday});
            }
            for (final item in value.whereType<Map<Object?, Object?>>()) {
              flattened.add({
                for (final entry in item.entries)
                  entry.key.toString(): entry.value,
                'weekday': weekday,
              });
            }
          });
          rows = flattened;
        }
      }
    }
    final entries = <TimetableEntry>[];
    for (final row in rows) {
      final weekday = _weekday(
        row['weekday'] ?? row['day_of_week'] ?? row['day'],
      );
      final start = _time(row['start_time'] ?? row['start']);
      final end = _time(row['end_time'] ?? row['end']);
      final activity =
          row['subject'] ?? row['activity'] ?? row['name'] ?? row['title'];
      if (weekday == null || start == null || end == null || activity == null) {
        continue;
      }
      entries.add(
        TimetableEntry(
          weekday: weekday,
          startTime: start,
          endTime: end,
          activity: activity.toString(),
        ),
      );
    }
    entries.sort((a, b) {
      final dayOrder = a.weekday.compareTo(b.weekday);
      return dayOrder != 0
          ? dayOrder
          : (_parseMinutes(a.startTime) ?? 0).compareTo(
              _parseMinutes(b.startTime) ?? 0,
            );
    });
    final immutableEntries = List<TimetableEntry>.unmodifiable(entries);
    _timetableCache[childId] = immutableEntries;
    final responseEtag = response.headers.value('etag');
    if (responseEtag != null) _timetableEtags[childId] = responseEtag;
    return immutableEntries;
  }

  static List<Map<String, dynamic>> _records(Object? data, List<String> keys) {
    if (data is List) return data.whereType<Map<String, dynamic>>().toList();
    if (data is! Map<String, dynamic>) {
      throw const FormatException('API response must be an object or list.');
    }
    final payload = data['data'];
    if (payload is List) {
      return payload.whereType<Map<String, dynamic>>().toList();
    }
    if (payload is Map<String, dynamic>) {
      return _records(payload, keys);
    }
    for (final key in keys) {
      final value = data[key];
      if (value is List) {
        return value.whereType<Map<String, dynamic>>().toList();
      }
      if (value is Map<String, dynamic>) return [value];
    }
    final results = data['results'];
    if (results is List)
      return results.whereType<Map<String, dynamic>>().toList();
    return const [];
  }

  static void _addMeal(
    Map<String, MealItem> destination,
    Object? type,
    Object? value,
  ) {
    final normalizedType = type?.toString().toLowerCase();
    if (!const {'breakfast', 'lunch', 'dinner'}.contains(normalizedType)) {
      return;
    }
    final fields = value is Map<String, dynamic> ? value : const {};
    destination[normalizedType!] = MealItem(
      name:
          fields['name']?.toString() ??
          fields['meal']?.toString() ??
          (value is String ? value : null),
      status: fields['status']?.toString(),
      source: (fields['source'] ?? fields['provided_by'])?.toString(),
    );
  }

  static ChildAttendanceStatus _attendanceStatus(Object? value) =>
      switch (value?.toString().toLowerCase()) {
        'present' => ChildAttendanceStatus.present,
        'absent' => ChildAttendanceStatus.absent,
        _ => ChildAttendanceStatus.notMarked,
      };

  static int? _weekday(Object? value) {
    if (value is int && value >= 0 && value <= 6) return value;
    if (value is! String) return null;
    return switch (value.toLowerCase()) {
      'sunday' || 'sun' || 'الأحد' => 0,
      'monday' || 'mon' || 'الاثنين' => 1,
      'tuesday' || 'tue' || 'الثلاثاء' => 2,
      'wednesday' || 'wed' || 'الأربعاء' => 3,
      'thursday' || 'thu' || 'الخميس' => 4,
      'friday' || 'fri' || 'الجمعة' => 5,
      'saturday' || 'sat' || 'السبت' => 6,
      _ => int.tryParse(value),
    };
  }

  static DateTime? _parseDate(Object? value) {
    if (value == null) return null;
    final date = DateTime.tryParse(value.toString());
    return date == null ? null : DateTime(date.year, date.month, date.day);
  }

  static String? _time(Object? value) {
    if (value == null) return null;
    final raw = value.toString();
    if (raw.contains('T')) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return DateFormat('HH:mm').format(parsed);
    }
    final match = RegExp(r'^(\d{1,2}:\d{2})').firstMatch(raw);
    return match?.group(1);
  }

  static String _dateKey(DateTime date) =>
      DateFormat('yyyy-MM-dd').format(date);
}

int? _parseMinutes(String value) {
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return null;
  return hour * 60 + minute;
}

bool _isSameDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;
