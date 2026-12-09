import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/features/children/data/models/child.dart';
import 'package:kidiimobile/features/children/data/repositories/children_repository.dart';

enum ChildrenStatus { initial, loading, loaded, error }

class ChildrenState {
  const ChildrenState({
    this.status = ChildrenStatus.initial,
    this.children = const [],
    this.selectedChildId,
    this.error,
  });

  final ChildrenStatus status;
  final List<Child> children;
  final String? selectedChildId;
  final Object? error;

  Child? get selectedChild {
    if (children.isEmpty) return null;
    for (final child in children) {
      if (child.id == selectedChildId) return child;
    }
    return children.first;
  }

  ChildrenState copyWith({
    ChildrenStatus? status,
    List<Child>? children,
    String? selectedChildId,
    Object? error,
  }) => ChildrenState(
    status: status ?? this.status,
    children: children ?? this.children,
    selectedChildId: selectedChildId ?? this.selectedChildId,
    error: error,
  );
}

class ChildrenCubit extends Cubit<ChildrenState> {
  ChildrenCubit(
    this._repository,
    DemoModeCubit demoMode, {
    ChildrenState initialState = const ChildrenState(),
  }) : _demoMode = demoMode,
       super(initialState) {
    _demoSubscription = _demoMode.stream.listen((_) => load(force: true));
  }

  final ChildrenRepository _repository;
  final DemoModeCubit _demoMode;
  late final StreamSubscription<bool> _demoSubscription;

  Future<void> load({bool force = false}) async {
    if (state.status == ChildrenStatus.loading ||
        (!force && state.status == ChildrenStatus.loaded)) {
      return;
    }
    emit(state.copyWith(status: ChildrenStatus.loading));
    try {
      final children = _demoMode.state
          ? _demoChildren
          : await _repository.fetchMine();
      if (!isClosed) {
        emit(state.copyWith(status: ChildrenStatus.loaded, children: children));
      }
    } catch (error) {
      if (!isClosed) {
        emit(state.copyWith(status: ChildrenStatus.error, error: error));
      }
    }
  }

  void selectChild(String childId) {
    emit(state.copyWith(selectedChildId: childId));
  }

  @override
  Future<void> close() async {
    await _demoSubscription.cancel();
    return super.close();
  }
}

const _demoChildren = [
  Child(
    id: 'demo-amine',
    firstName: 'Amine',
    lastName: 'Benali',
    firstNameAr: 'أمين',
    lastNameAr: 'بن علي',
    className: 'Classe Soleil',
    classNameAr: 'قسم الشمس',
    attendanceStatus: ChildAttendanceStatus.present,
  ),
  Child(
    id: 'demo-lina',
    firstName: 'Lina',
    lastName: 'Benali',
    firstNameAr: 'لينة',
    lastNameAr: 'بن علي',
    className: 'Classe Étoile',
    classNameAr: 'قسم النجمة',
    attendanceStatus: ChildAttendanceStatus.notArrived,
  ),
  Child(
    id: 'demo-yacine',
    firstName: 'Yacine',
    lastName: 'Benali',
    firstNameAr: 'ياسين',
    lastNameAr: 'بن علي',
    className: 'Classe Lune',
    classNameAr: 'قسم القمر',
    attendanceStatus: ChildAttendanceStatus.absent,
  ),
];
