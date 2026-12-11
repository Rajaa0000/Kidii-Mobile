import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/device/permissions_service.dart';

enum NotificationPermissionStatus { loading, loaded, error }

class NotificationPermissionState {
  const NotificationPermissionState._({
    required this.status,
    this.granted,
    this.error,
  });

  const NotificationPermissionState.loading()
    : this._(status: NotificationPermissionStatus.loading);

  const NotificationPermissionState.loaded(bool granted)
    : this._(status: NotificationPermissionStatus.loaded, granted: granted);

  const NotificationPermissionState.error(Object error)
    : this._(status: NotificationPermissionStatus.error, error: error);

  final NotificationPermissionStatus status;
  final bool? granted;
  final Object? error;
}

class NotificationPermissionCubit extends Cubit<NotificationPermissionState> {
  NotificationPermissionCubit(this._permissions)
    : super(const NotificationPermissionState.loading()) {
    refresh();
  }

  final PermissionsService _permissions;

  Future<void> refresh() async {
    emit(const NotificationPermissionState.loading());
    try {
      final granted = await _permissions.notificationsGranted();
      if (!isClosed) emit(NotificationPermissionState.loaded(granted));
    } catch (error) {
      if (!isClosed) emit(NotificationPermissionState.error(error));
    }
  }

  Future<bool> requestNotifications() async {
    try {
      final granted = await _permissions.requestNotifications();
      await refresh();
      return granted;
    } catch (error) {
      if (!isClosed) emit(NotificationPermissionState.error(error));
      rethrow;
    }
  }
}
