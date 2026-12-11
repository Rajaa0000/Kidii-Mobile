import 'package:dio/dio.dart';
import 'package:kidiimobile/core/constants/api_endpoints.dart';
import 'package:kidiimobile/features/home/data/home_summary.dart';

class HomeRemoteDataSource {
  HomeRemoteDataSource(this._dio);

  final Dio _dio;

  Future<HomeSummary> fetchForChild(String childId) async {
    final response = await _dio.get(ApiEndpoints.childHome(childId));
    return HomeSummary.fromJson(response.data as Map<String, dynamic>);
  }
}
