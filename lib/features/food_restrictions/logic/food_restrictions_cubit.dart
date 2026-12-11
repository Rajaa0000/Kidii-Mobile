import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/features/food_restrictions/data/models/food_restriction.dart';
import 'package:kidiimobile/features/food_restrictions/data/repositories/food_restrictions_repository.dart';

class FoodRestrictionsState {
  const FoodRestrictionsState({
    this.childId,
    this.restrictions = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.error,
  });

  final String? childId;
  final List<FoodRestriction> restrictions;
  final bool isLoading;
  final bool isSaving;
  final Object? error;

  FoodRestrictionsState copyWith({
    String? childId,
    List<FoodRestriction>? restrictions,
    bool? isLoading,
    bool? isSaving,
    Object? error,
    bool clearError = false,
  }) => FoodRestrictionsState(
    childId: childId ?? this.childId,
    restrictions: restrictions ?? this.restrictions,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    error: clearError ? null : error ?? this.error,
  );
}

class FoodRestrictionsCubit extends Cubit<FoodRestrictionsState> {
  FoodRestrictionsCubit(this._repository)
    : super(const FoodRestrictionsState());

  final FoodRestrictionsRepository _repository;
  int _loadGeneration = 0;

  Future<void> loadForChild(String? childId) async {
    final generation = ++_loadGeneration;
    if (childId == null) {
      emit(const FoodRestrictionsState());
      return;
    }

    emit(FoodRestrictionsState(childId: childId, isLoading: true));
    try {
      final restrictions = await _repository.loadForChild(childId);
      if (isClosed || generation != _loadGeneration) return;
      emit(FoodRestrictionsState(childId: childId, restrictions: restrictions));
    } catch (error) {
      if (isClosed || generation != _loadGeneration) return;
      emit(FoodRestrictionsState(childId: childId, error: error));
    }
  }

  Future<void> addRestriction(
    String childId,
    FoodRestriction restriction,
  ) async {
    final value = restriction.name.trim();
    if (value.isEmpty || state.isSaving) return;
    if (state.childId != childId || state.isLoading || state.error != null) {
      await loadForChild(childId);
    }
    if (isClosed ||
        state.childId != childId ||
        state.isLoading ||
        state.error != null) {
      return;
    }

    final updatedRestrictions = [
      ...state.restrictions,
      FoodRestriction(name: value, isAllergy: restriction.isAllergy),
    ];
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _repository.saveForChild(childId, updatedRestrictions);
      if (isClosed || state.childId != childId) return;
      final savedRestrictions = await _repository.loadForChild(childId);
      if (isClosed || state.childId != childId) return;
      emit(
        state.copyWith(
          restrictions: savedRestrictions,
          isSaving: false,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed || state.childId != childId) return;
      emit(state.copyWith(isSaving: false, error: error));
    }
  }

  Future<void> removeRestriction(String childId, int index) async {
    if (state.isSaving) return;
    if (state.childId != childId || state.isLoading || state.error != null) {
      await loadForChild(childId);
    }
    if (isClosed ||
        state.childId != childId ||
        state.isLoading ||
        state.error != null ||
        index < 0 ||
        index >= state.restrictions.length) {
      return;
    }

    final updatedRestrictions = List<FoodRestriction>.of(state.restrictions)
      ..removeAt(index);
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _repository.saveForChild(childId, updatedRestrictions);
      if (isClosed || state.childId != childId) return;
      final savedRestrictions = await _repository.loadForChild(childId);
      if (isClosed || state.childId != childId) return;
      emit(
        state.copyWith(
          restrictions: savedRestrictions,
          isSaving: false,
          clearError: true,
        ),
      );
    } catch (error) {
      if (isClosed || state.childId != childId) return;
      emit(state.copyWith(isSaving: false, error: error));
    }
  }
}
