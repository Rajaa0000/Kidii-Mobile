import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/home/data/home_remote_datasource.dart';
import 'package:kidiimobile/features/home/data/home_summary.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState {
  const HomeState({
    this.status = HomeStatus.initial,
    this.summary,
    this.error,
    this.childId,
  });

  final HomeStatus status;
  final HomeSummary? summary;
  final Object? error;
  final String? childId;
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._remote, this._demoMode) : super(const HomeState());

  final HomeRemoteDataSource _remote;
  final DemoModeCubit _demoMode;
  int _requestId = 0;

  Future<void> load(String childId, ChildAttendanceStatus? childStatus) async {
    if (state.childId == childId && state.status == HomeStatus.loading) return;
    final requestId = ++_requestId;
    emit(HomeState(status: HomeStatus.loading, childId: childId));
    try {
      final summary = _demoMode.state
          ? HomeSummary(status: childStatus ?? ChildAttendanceStatus.notMarked)
          : await _remote.fetchForChild(childId);
      if (requestId == _requestId && !isClosed) {
        emit(
          HomeState(
            status: HomeStatus.loaded,
            childId: childId,
            summary: summary,
          ),
        );
      }
    } catch (error) {
      if (requestId == _requestId && !isClosed) {
        emit(
          HomeState(status: HomeStatus.error, childId: childId, error: error),
        );
      }
    }
  }

  void clear() {
    _requestId++;
    emit(const HomeState());
  }
}
