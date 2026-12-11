import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/features/alerts/data/repositories/alerts_repository.dart';

class AlertsState {
  const AlertsState({required this.demoMode, this.readChildIds = const {}});

  final bool demoMode;
  final Set<String> readChildIds;

  int unreadCount(String childId) =>
      demoMode && !readChildIds.contains(childId) ? 2 : 0;
}

class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(DemoModeCubit demoMode, {AlertsRepository? repository})
    : _demoMode = demoMode,
      _repository = repository,
      super(AlertsState(demoMode: demoMode.state)) {
    if (_repository != null) unawaited(load());
    _demoSubscription = _demoMode.stream.listen((enabled) {
      if (enabled) {
        unawaited(load());
      } else {
        emit(const AlertsState(demoMode: false));
      }
    });
  }

  final DemoModeCubit _demoMode;
  final AlertsRepository? _repository;
  late final StreamSubscription<bool> _demoSubscription;

  Future<void> load() async {
    final repository = _repository;
    if (repository == null) return;
    final readChildIds = await repository.loadReadChildIds();
    if (isClosed) return;
    emit(AlertsState(demoMode: _demoMode.state, readChildIds: readChildIds));
  }

  Future<void> markAllRead(String childId) async {
    await _repository?.markAllRead(childId);
    if (isClosed) return;
    emit(
      AlertsState(
        demoMode: state.demoMode,
        readChildIds: {...state.readChildIds, childId},
      ),
    );
  }

  @override
  Future<void> close() async {
    await _demoSubscription.cancel();
    return super.close();
  }
}
