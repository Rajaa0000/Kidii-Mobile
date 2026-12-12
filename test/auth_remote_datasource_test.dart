import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';

void main() {
  test(
    'login sends email and password and returns token pair',
    () async {
      final adapter = _StubAdapter((_) => _jsonResponse({
        'user': {'id': 7, 'role': 'parent'},
        'tokens': {'access': 'access-new', 'refresh': 'refresh-new'},
      }));
      final source = AuthRemoteDataSource(_dio(adapter));

      final result = await source.login('parent@example.test', 'password123');

      final request = adapter.requests.single;
      expect(request.uri.path, '/api/v1/auth/login/');
      expect(request.data, {
        'email': 'parent@example.test',
        'password': 'password123',
      });
      expect(result['tokens']['access'], 'access-new');
    },
  );

  test(
    'session check sends both tokens and saves rotated token pair',
    () async {
      final adapter = _StubAdapter(
        (_) => _jsonResponse({
          'data': {
            'user': {'id': 'parent-1', 'is_active': true, 'language': 'fr'},
            'kindergarten': {
              'name': 'Les Petits',
              'is_active': true,
              'lunch': true,
            },
            'tokens': {'access': 'access-new', 'refresh': 'refresh-new'},
          },
        }),
      );
      final tokens = _MemoryTokenStorage();
      final repository = AuthRepository(
        AuthRemoteDataSource(_dio(adapter)),
        tokens,
      );

      final result = await repository.verifyCurrentSession();

      expect(adapter.requests.single.uri.path, '/api/v1/auth/session/');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer access-old',
      );
      expect(adapter.requests.single.headers['X-Refresh-Token'], 'refresh-old');
      expect(tokens.access, 'access-new');
      expect(tokens.refresh, 'refresh-new');
      expect(result?.session.kindergartenName, 'Les Petits');
      expect(result?.session.lunch, isTrue);
    },
  );

}

Dio _dio(_StubAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://kidii.example/api/v1'))
      ..httpClientAdapter = adapter;

ResponseBody _jsonResponse(Object body) => ResponseBody.fromString(
  jsonEncode(body),
  200,
  headers: const {
    Headers.contentTypeHeader: ['application/json'],
  },
);

class _MemoryTokenStorage extends TokenStorage {
  String? access = 'access-old';
  String? refresh = 'refresh-old';

  @override
  Future<String?> readAccess() async => access;

  @override
  Future<String?> readRefresh() async => refresh;

  @override
  Future<void> save(String newAccess, String newRefresh) async {
    access = newAccess;
    refresh = newRefresh;
  }
}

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
