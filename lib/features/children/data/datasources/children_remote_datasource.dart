import 'package:dio/dio.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';

class ChildrenRemoteDataSource {
  ChildrenRemoteDataSource(this._dio);
  final Dio _dio;

  Future<List<Child>> fetchMine() async {
    final res = await _dio.get(ApiEndpoints.myChildren);
    return (res.data as List).map((e) => Child.fromJson(e as Map<String, dynamic>)).toList();
  }
}
