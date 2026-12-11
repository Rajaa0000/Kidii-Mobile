import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';

void main() {
  test(
    'signup sends terms and stable device ID to parent signup endpoint',
    () async {
      final adapter = _StubAdapter((_) => _jsonResponse({'message': 'sent'}));
      final source = AuthRemoteDataSource(_dio(adapter));

      await source.signup('parent@example.test', 'password123', 'device-id');

      final request = adapter.requests.single;
      expect(request.uri.path, '/api/v1/auth/signup/');
      expect(request.data, {
        'email': 'parent@example.test',
        'password': 'password123',
        'accept_terms': true,
        'device_id': 'device-id',
      });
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

  test('resend uses purpose and has no client countdown parameter', () async {
    final adapter = _StubAdapter((_) => _jsonResponse({'message': 'sent'}));
    final source = AuthRemoteDataSource(_dio(adapter));

    await source.resendCode('parent@example.test', 'login');

    expect(adapter.requests.single.uri.path, '/api/v1/auth/code/resend/');
    expect(adapter.requests.single.data, {
      'email': 'parent@example.test',
      'purpose': 'login',
    });
  });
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
