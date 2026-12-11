import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/storage/app_preferences.dart';

class NotificationSettingsState {
  const NotificationSettingsState({
    this.isEnabled = true,
    this.isLoading = true,
    this.isSaving = false,
    this.error,
  });

  final bool isEnabled;
  final bool isLoading;
  final bool isSaving;
  final Object? error;

  NotificationSettingsState copyWith({
    bool? isEnabled,
    bool? isLoading,
    bool? isSaving,
    Object? error,
    bool clearError = false,
  }) => NotificationSettingsState(
    isEnabled: isEnabled ?? this.isEnabled,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    error: clearError ? null : error ?? this.error,
  );
}

class NotificationSettingsCubit extends Cubit<NotificationSettingsState> {
  NotificationSettingsCubit(this._preferences)
    : super(const NotificationSettingsState()) {
    unawaited(load());
  }

  final AppPreferences _preferences;
  int _generation = 0;

  Future<void> load() async {
    final generation = ++_generation;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final enabled = await _preferences.readNotificationsEnabled();
      if (!isClosed && generation == _generation) {
        emit(
          state.copyWith(
            isEnabled: enabled,
            isLoading: false,
            clearError: true,
          ),
        );
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(state.copyWith(isLoading: false, error: error));
      }
    }
  }

  Future<void> setEnabled(bool enabled) async {
    if (state.isLoading || state.isSaving || isClosed) return;
    final generation = ++_generation;
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _preferences.writeNotificationsEnabled(enabled);
      if (!isClosed && generation == _generation) {
        emit(
          state.copyWith(isEnabled: enabled, isSaving: false, clearError: true),
        );
      }
    } catch (error) {
      if (!isClosed && generation == _generation) {
        emit(state.copyWith(isSaving: false, error: error));
      }
    }
  }
}
