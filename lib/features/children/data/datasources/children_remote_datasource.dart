import 'package:dio/dio.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';

class ChildrenRemoteDataSource {
  ChildrenRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Child>> fetchMine() async {
    final res = await _dio.get(ApiEndpoints.parentChildren);
    final response = res.data is Map<String, dynamic> &&
            (res.data as Map<String, dynamic>)['data'] != null
        ? (res.data as Map<String, dynamic>)['data']
        : res.data;
    final rows = response is List
        ? response
        : (response as Map<String, dynamic>)['children'] as List;
    return rows
        .map((row) => Child.fromJson(row as Map<String, dynamic>))
        .toList(growable: false);
  }
}
