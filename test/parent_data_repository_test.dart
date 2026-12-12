import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/parent_data/data/parent_data_repository.dart';

void main() {
  test(
    'attendance uses the requested week and counts only present/absent',
    () async {
      final adapter = _StubAdapter(
        (_) => _jsonResponse({
          'days': [
            {
              'date': '2026-03-01',
              'status': 'present',
              'arrival_time': '08:10',
            },
            {
              'date': '2026-03-02',
              'status': 'absent',
              'departure_time': '16:20',
              'picked_up_by': 'Parent',
            },
            {'date': '2026-03-03', 'status': 'not_marked'},
          ],
        }),
      );
      final repository = ParentDataRepository(_dio(adapter));

      final result = await repository.fetchAttendance(
        'child-1',
        DateTime(2026, 3, 1),
      );

      expect(
        adapter.requests.single.uri.path,
        '/api/v1/parent/children/child-1/attendance/',
      );
      expect(
        adapter.requests.single.queryParameters['week_start'],
        '2026-03-01',
      );
      expect(result.presentCount, 1);
      expect(result.absentCount, 1);
      expect(result.days.last.status, ChildAttendanceStatus.notMarked);
      expect(result.days[1].departureTime, '16:20');
      expect(result.days[1].pickedUpBy, 'Parent');
    },
  );

  test('meal parsing ignores snack records', () async {
    final adapter = _StubAdapter(
      (_) => _jsonResponse({
        'days': [
          {
            'date': '2026-03-01',
            'meals': [
              {'type': 'lunch', 'name': 'Soup', 'status': 'eaten'},
              {'type': 'snack', 'name': 'Fruit', 'status': 'eaten'},
            ],
          },
        ],
      }),
    );
    final repository = ParentDataRepository(_dio(adapter));

    final days = await repository.fetchMeals('child-1', DateTime(2026, 3, 1));

    expect(days.single.meals.keys, ['lunch']);
    expect(days.single.meals['lunch']?.name, 'Soup');
    expect(adapter.requests.single.queryParameters['week_start'], '2026-03-01');
  });

  test('timetable sends ETag and reuses cached entries on 304', () async {
    late final _StubAdapter adapter;
    adapter = _StubAdapter((request) {
      if (adapter.requests.length == 1) {
        return _jsonResponse(
          {
            'timetable': [
              {
                'weekday': 'monday',
                'start_time': '09:00:00',
                'end_time': '10:00:00',
                'subject': 'Art',
                'note': 'ignored',
              },
            ],
          },
          headers: {
            Headers.contentTypeHeader: ['application/json'],
            'etag': ['"schedule-v1"'],
          },
        );
      }
      return ResponseBody.fromString('', 304);
    });
    final repository = ParentDataRepository(_dio(adapter));

    final first = await repository.fetchTimetable('child-1');
    final second = await repository.fetchTimetable('child-1');

    expect(adapter.requests[1].headers['If-None-Match'], '"schedule-v1"');
    expect(second, first);
    expect(second.single.activity, 'Art');
    expect(second.single.weekday, 1);
  });

  test('timetable parses backend day-map response', () async {
    final adapter = _StubAdapter(
      (_) => _jsonResponse({
        'days': {
          '1': [
            {
              'start_time': '09:00',
              'end_time': '10:00',
              'activity': 'Morning circle',
            },
          ],
          '3': [
            {'start_time': '11:00', 'end_time': '11:30', 'activity': 'Drawing'},
          ],
        },
      }),
    );
    final repository = ParentDataRepository(_dio(adapter));

    final entries = await repository.fetchTimetable('child-1');

    expect(entries, hasLength(2));
    expect(entries.first.weekday, 1);
    expect(entries.first.activity, 'Morning circle');
    expect(entries.last.weekday, 3);
  });
}

Dio _dio(_StubAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://kidii.example/api/v1'))
      ..httpClientAdapter = adapter;

ResponseBody _jsonResponse(
  Object body, {
  Map<String, List<String>> headers = const {
    Headers.contentTypeHeader: ['application/json'],
  },
}) => ResponseBody.fromString(jsonEncode(body), 200, headers: headers);

class _StubAdapter implements HttpClientAdapter {
  _StubAdapter(this._respond);

  final ResponseBody Function(RequestOptions) _respond;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _respond(options);
  }

  @override
  void close({bool force = false}) {}
}
