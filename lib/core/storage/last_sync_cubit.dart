import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';

class LastSyncState {
  const LastSyncState({this.lastSyncedAt, this.isLoading = true, this.error});

  final DateTime? lastSyncedAt;
  final bool isLoading;
  final Object? error;

  LastSyncState copyWith({
    DateTime? lastSyncedAt,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) => LastSyncState(
    lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
  );
}

class LastSyncCubit extends Cubit<LastSyncState> {
  LastSyncCubit(this._preferences) : super(const LastSyncState()) {
    unawaited(load());
  }

  final AppPreferences _preferences;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    try {
      final lastSyncedAt = await _preferences.readLastSyncAt();
      if (!isClosed && generation == _generation) {
        emit(LastSyncState(lastSyncedAt: lastSyncedAt, isLoading: false));
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(LastSyncState(isLoading: false, error: error));
      }
    }
  }

  Future<void> recordSync({DateTime? time}) async {
    final generation = ++_generation;
    final syncedAt = (time ?? DateTime.now()).toUtc();
    try {
      await _preferences.writeLastSyncAt(syncedAt);
      if (!isClosed && generation == _generation) {
        emit(LastSyncState(lastSyncedAt: syncedAt, isLoading: false));
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(state.copyWith(isLoading: false, error: error));
      }
    }
  }

  Future<void> clear() async {
    final generation = ++_generation;
    await _preferences.clearLastSyncAt();
    if (!isClosed && generation == _generation) {
      emit(const LastSyncState(isLoading: false));
    }
  }

  bool shouldRefresh({
    Duration maxAge = const Duration(minutes: 10),
    DateTime? now,
  }) {
    final lastSyncedAt = state.lastSyncedAt;
    if (lastSyncedAt == null) return true;
    return (now ?? DateTime.now()).toUtc().difference(lastSyncedAt) >= maxAge;
  }
}
