import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.code,
    this.networkError = false,
  });
  final String message;
  final int? statusCode;
  final String? code; // machine-readable code from the backend, if any
  final bool networkError;

  bool get isOffline => networkError;
  bool get isUnauthorized => statusCode == 401 || statusCode == 400;

  static ApiException from(Object e) {
    if (e is ApiException) return e;
    if (e is DioException) {
      final data = e.response?.data;
      final error = data is Map ? data['error'] : null;
      final errorBody = error is Map ? error : data;
      final code = error is String
          ? error
          : errorBody is Map
          ? errorBody['code']?.toString()
          : null;
      return ApiException(
        'Request failed',
        statusCode: e.response?.statusCode,
        code: code,
        networkError: e.response == null && e.type != DioExceptionType.cancel,
      );
    }
    return ApiException('unknown');
  }
}
