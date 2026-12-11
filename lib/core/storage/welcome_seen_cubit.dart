import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';

class WelcomeSeenState {
  const WelcomeSeenState({
    this.hasSeen = false,
    this.isLoading = true,
    this.error,
  });

  final bool hasSeen;
  final bool isLoading;
  final Object? error;

  WelcomeSeenState copyWith({
    bool? hasSeen,
    bool? isLoading,
    Object? error,
    bool clearError = false,
  }) => WelcomeSeenState(
    hasSeen: hasSeen ?? this.hasSeen,
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
  );
}

class WelcomeSeenCubit extends Cubit<WelcomeSeenState> {
  WelcomeSeenCubit(this._preferences) : super(const WelcomeSeenState()) {
    unawaited(load());
  }

  final AppPreferences _preferences;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    try {
      final hasSeen = await _preferences.readWelcomeSeen();
      if (!isClosed && generation == _generation) {
        emit(WelcomeSeenState(hasSeen: hasSeen, isLoading: false));
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(WelcomeSeenState(isLoading: false, error: error));
      }
    }
  }

  Future<void> markSeen() async {
    if (state.isLoading) await load();
    if (state.hasSeen || isClosed) return;
    final generation = ++_generation;
    try {
      await _preferences.writeWelcomeSeen();
      if (!isClosed && generation == _generation) {
        emit(const WelcomeSeenState(hasSeen: true, isLoading: false));
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(state.copyWith(isLoading: false, error: error));
      }
    }
  }
}
