import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';

enum AuthStatus { unknown, signedOut, signedIn, sessionUpdated }

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
    required DemoModeCubit demoMode,
    required SettingsReturnCubit settingsReturn,
    Future<void> Function()? clearUserCache,
    void Function(ParentSession session)? onSessionVerified,
    AuthStatus initialStatus = AuthStatus.unknown,
  }) : _authRepository = authRepository,
       _tokenStorage = tokenStorage,
       _demoMode = demoMode,
       _settingsReturn = settingsReturn,
       _clearUserCache = clearUserCache,
       _onSessionVerified = onSessionVerified,
       super(initialStatus);

  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final DemoModeCubit _demoMode;
  final SettingsReturnCubit _settingsReturn;
  final Future<void> Function()? _clearUserCache;
  final void Function(ParentSession session)? _onSessionVerified;
  ParentSession? session;
  ApiException? authError;

  Future<void> restoreSession() async {
    final token = await _tokenStorage.readAccess();
    if (isClosed) return;
    final pendingSettingsReturn = _settingsReturn.state;
    final isDemoMode = _demoMode.state;
    if (token == null && pendingSettingsReturn && isDemoMode) {
      emit(AuthStatus.signedIn);
      return;
    }
    if (token == null && pendingSettingsReturn) {
      await _settingsReturn.consume();
      if (isClosed) return;
    }
    if (token == null) {
      emit(AuthStatus.signedOut);
      return;
    }
    emit(AuthStatus.signedIn);
    try {
      final check = await _authRepository.verifyCurrentSession();
      if (isClosed) return;
      if (check == null) {
        await _clearInvalidSession();
        return;
      }
      session = check.session;
      if (!session!.isActive || !session!.kindergartenIsActive) {
        await _clearInvalidSession(reason: 'account_inactive');
        return;
      }
      _onSessionVerified?.call(check.session);
      emit(AuthStatus.sessionUpdated);
      emit(AuthStatus.signedIn);
    } on ApiException catch (error) {
      if (error.statusCode == 401 ||
          error.statusCode == 403 ||
          error.code == 'account_inactive' ||
          error.code == 'kindergarten_inactive') {
        await _clearInvalidSession(
          reason:
              error.code ??
              (error.statusCode == 403 ? 'account_inactive' : null),
        );
      }
    }
  }

  Future<bool> login(String email, String password) async {
    authError = null;
    final requiresVerification = await _authRepository.login(email, password);
    if (!requiresVerification) _signedIn();
    return requiresVerification;
  }

  Future<void> verifyCode(
    String email,
    String code, {
    required bool isLogin,
  }) async {
    await _authRepository.verifyCode(email, code, isLogin: isLogin);
    _signedIn();
  }

  Future<void> loadProfile() async {
    late final ParentSession profile;
    try {
      profile = await _authRepository.fetchProfile();
    } on ApiException catch (error) {
      if (error.statusCode == 401 ||
          error.statusCode == 403 ||
          error.code == 'account_inactive' ||
          error.code == 'kindergarten_inactive') {
        await _clearInvalidSession(
          reason:
              error.code ??
              (error.statusCode == 403 ? 'account_inactive' : null),
        );
        return;
      }
      rethrow;
    }
    if (isClosed) return;
    if (!profile.isActive || !profile.kindergartenIsActive) {
      await _clearInvalidSession(reason: 'account_inactive');
      return;
    }
    session = profile;
    _onSessionVerified?.call(profile);
    emit(AuthStatus.sessionUpdated);
    emit(AuthStatus.signedIn);
  }

  Future<void> logout() async {
    authError = null;
    session = null;
    if (_demoMode.state) {
      _demoMode.disable();
      try {
        await _clearUserCache?.call();
      } finally {
        emit(AuthStatus.signedOut);
      }
      return;
    }
    try {
      await _authRepository.logout();
    } finally {
      try {
        await _clearUserCache?.call();
      } finally {
        emit(AuthStatus.signedOut);
      }
    }
  }

  void expire() {
    authError = null;
    session = null;
    emit(AuthStatus.signedOut);
    final clearUserCache = _clearUserCache;
    if (clearUserCache != null) unawaited(clearUserCache());
  }

  void enterDemoMode() {
    _demoMode.enable();
    emit(AuthStatus.signedIn);
  }

  void clearAuthError() {
    authError = null;
  }

  Future<void> _clearInvalidSession({String? reason}) async {
    await _authRepository.clearTokens();
    await _clearUserCache?.call();
    session = null;
    authError = reason == null
        ? null
        : ApiException(reason, code: reason, statusCode: 403);
    emit(AuthStatus.signedOut);
  }

  void _signedIn() {
    authError = null;
    emit(AuthStatus.signedIn);
  }
}
