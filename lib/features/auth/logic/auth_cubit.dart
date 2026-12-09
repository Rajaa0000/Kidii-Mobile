import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/core/config/demo_mode_cubit.dart';
import 'package:kidiimobile/core/config/mock_auth.dart';
import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/storage/settings_return_cubit.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/features/devices/data/device_repository.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit({
    required AuthRepository authRepository,
    required TokenStorage tokenStorage,
    required DemoModeCubit demoMode,
    required SettingsReturnCubit settingsReturn,
    required DeviceRepository deviceRepository,
    AuthStatus initialStatus = AuthStatus.unknown,
  }) : _authRepository = authRepository,
       _tokenStorage = tokenStorage,
       _demoMode = demoMode,
       _settingsReturn = settingsReturn,
       _deviceRepository = deviceRepository,
       super(initialStatus);

  final AuthRepository _authRepository;
  final TokenStorage _tokenStorage;
  final DemoModeCubit _demoMode;
  final SettingsReturnCubit _settingsReturn;
  final DeviceRepository _deviceRepository;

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
    emit(token == null ? AuthStatus.signedOut : AuthStatus.signedIn);
  }

  Future<void> login(String email, String password) async {
    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 600));
      enterDemoMode();
      return;
    }
    await _authRepository.login(email, password);
    _signedIn();
  }

  Future<void> verifyCode(String email, String code) async {
    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (code != kMockCode) {
        throw ApiException('invalid code', statusCode: 400);
      }
      enterDemoMode();
      return;
    }
    await _authRepository.verifyCode(email, code);
    _signedIn();
  }

  Future<void> logout() async {
    if (_demoMode.state) {
      _demoMode.disable();
      emit(AuthStatus.signedOut);
      return;
    }
    await _authRepository.logout();
    emit(AuthStatus.signedOut);
  }

  void expire() => emit(AuthStatus.signedOut);

  void enterDemoMode() {
    _demoMode.enable();
    emit(AuthStatus.signedIn);
  }

  void _signedIn() {
    emit(AuthStatus.signedIn);
    _deviceRepository.registerPushToken();
  }
}
