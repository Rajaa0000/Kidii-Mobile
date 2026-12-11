import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';
import 'package:kidiimobile/core/storage/last_sync_cubit.dart';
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
    bool clearSelectedChildId = false,
    Object? error,
  }) => ChildrenState(
    status: status ?? this.status,
    children: children ?? this.children,
    selectedChildId: clearSelectedChildId
        ? null
        : selectedChildId ?? this.selectedChildId,
    error: error,
  );
}

class ChildrenCubit extends Cubit<ChildrenState> {
  ChildrenCubit(
    this._repository,
    DemoModeCubit demoMode, {
    required AppPreferences preferences,
    LastSyncCubit? lastSyncCubit,
    ChildrenState initialState = const ChildrenState(),
  }) : _preferences = preferences,
       _lastSyncCubit = lastSyncCubit,
       _demoMode = demoMode,
       super(initialState) {
    _demoSubscription = _demoMode.stream.listen((_) => load(force: true));
  }

  final ChildrenRepository _repository;
  final AppPreferences _preferences;
  final LastSyncCubit? _lastSyncCubit;
  final DemoModeCubit _demoMode;
  late final StreamSubscription<bool> _demoSubscription;
  int _loadGeneration = 0;

  Future<void> load({bool force = false}) async {
    if (state.status == ChildrenStatus.loading ||
        (!force && state.status == ChildrenStatus.loaded)) {
      return;
    }
    final generation = ++_loadGeneration;
    emit(state.copyWith(status: ChildrenStatus.loading));
    try {
      final result = _demoMode.state ? null : await _repository.fetchMine();
      final children = result?.children ?? _demoChildren;
      if (generation != _loadGeneration || isClosed) return;
      if (result != null && !result.isFromCache) {
        await _lastSyncCubit?.recordSync();
      }
      if (generation != _loadGeneration || isClosed) return;
      final storedSelectedId = await _preferences.readSelectedChildId();
      if (generation != _loadGeneration || isClosed) return;
      final selectedChildId =
          children.any((child) => child.id == storedSelectedId)
          ? storedSelectedId
          : children.isEmpty
          ? null
          : children.first.id;
      if (storedSelectedId != selectedChildId) {
        await _preferences.writeSelectedChildId(selectedChildId);
      }
      if (generation == _loadGeneration && !isClosed) {
        emit(
          state.copyWith(
            status: ChildrenStatus.loaded,
            children: children,
            selectedChildId: selectedChildId,
            clearSelectedChildId: selectedChildId == null,
          ),
        );
      }
    } catch (error) {
      if (generation == _loadGeneration && !isClosed) {
        emit(state.copyWith(status: ChildrenStatus.error, error: error));
      }
    }
  }

  void clearAccountData() {
    _loadGeneration++;
    if (!isClosed) emit(const ChildrenState());
  }

  Future<void> selectChild(String childId) async {
    if (!state.children.any((child) => child.id == childId)) {
      throw ArgumentError.value(childId, 'childId', 'Child is not loaded.');
    }
    await _preferences.writeSelectedChildId(childId);
    if (!isClosed) emit(state.copyWith(selectedChildId: childId));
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
    attendanceStatus: ChildAttendanceStatus.notMarked,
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
