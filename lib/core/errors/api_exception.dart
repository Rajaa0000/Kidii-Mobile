import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.code});
  final String message;
  final int? statusCode;
  final String? code; // machine-readable code from the backend, if any

  bool get isOffline => statusCode == null;
  bool get isUnauthorized => statusCode == 401 || statusCode == 400;

  static ApiException from(Object e) {
    if (e is ApiException) return e;
    if (e is DioException) {
      final data = e.response?.data;
      final msg = data is Map ? (data['message'] ?? data['error'])?.toString() : null;
      return ApiException(msg ?? 'error', statusCode: e.response?.statusCode, code: data is Map ? data['code']?.toString() : null);
    }
    return ApiException('unknown');
  }
}
