import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/features/children/data/datasources/children_remote_datasource.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';

class ChildrenRepository {
  ChildrenRepository(this._remote);
  final ChildrenRemoteDataSource _remote;

  Future<List<Child>> fetchMine() async {
    try {
      return await _remote.fetchMine();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
