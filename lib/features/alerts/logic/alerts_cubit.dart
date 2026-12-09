import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';

class AlertsState {
  const AlertsState({required this.demoMode, this.readChildIds = const {}});

  final bool demoMode;
  final Set<String> readChildIds;

  int unreadCount(String childId) =>
      demoMode && !readChildIds.contains(childId) ? 2 : 0;
}

class AlertsCubit extends Cubit<AlertsState> {
  AlertsCubit(DemoModeCubit demoMode)
    : _demoMode = demoMode,
      super(AlertsState(demoMode: demoMode.state)) {
    _demoSubscription = _demoMode.stream.listen((enabled) {
      emit(AlertsState(demoMode: enabled));
    });
  }

  final DemoModeCubit _demoMode;
  late final StreamSubscription<bool> _demoSubscription;

  void markAllRead(String childId) {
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
