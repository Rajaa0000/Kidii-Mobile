import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';
import 'package:kidiimobile/core/config/mock_auth.dart';
import 'package:kidiimobile/core/errors/api_exception.dart';
import 'package:kidiimobile/core/network/api_client.dart';
import 'package:kidiimobile/core/storage/token_storage.dart';
import 'package:kidiimobile/core/storage/settings_return_state.dart';
import 'package:kidiimobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kidiimobile/features/auth/data/repositories/auth_repository.dart';
import 'package:kidiimobile/features/devices/data/device_repository.dart';

final authRemoteDataSourceProvider =
    Provider((ref) => AuthRemoteDataSource(ref.watch(dioProvider)));
final authRepositoryProvider = Provider((ref) => AuthRepository(
    ref.watch(authRemoteDataSourceProvider), ref.watch(tokenStorageProvider)));

enum AuthStatus { unknown, signedOut, signedIn }

class AuthController extends Notifier<AuthStatus> {
  @override
  AuthStatus build() {
    _restore();
    return AuthStatus.unknown; // splash until the saved session is checked
  }

  Future<void> _restore() async {
    final token = await ref.read(tokenStorageProvider).readAccess();
    final pendingSettingsReturn = ref.read(settingsReturnPendingProvider);
    final isDemoMode = ref.read(demoModeProvider);
    if (token == null && pendingSettingsReturn && isDemoMode) {
      state = AuthStatus.signedIn;
      return;
    }
    if (token == null && pendingSettingsReturn) {
      ref.read(settingsReturnPendingProvider.notifier).state = false;
      await clearSettingsReturnState();
    }
    state = token == null ? AuthStatus.signedOut : AuthStatus.signedIn;
  }

  Future<void> login(String email, String password) async {
    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 600)); // no backend yet
      enterDemoMode();
      return;
    }
    await ref.read(authRepositoryProvider).login(email, password);
    _signedIn();
  }

  Future<void> verifyCode(String email, String code) async {
    if (kMockAuth) {
      await Future.delayed(const Duration(milliseconds: 600));
      if (code != kMockCode) throw ApiException('invalid code', statusCode: 400);
      enterDemoMode();
      return;
    }
    await ref.read(authRepositoryProvider).verifyCode(email, code);
    _signedIn();
  }

  Future<void> logout() async {
    if (ref.read(demoModeProvider)) {
      ref.read(demoModeProvider.notifier).state = false;
      state = AuthStatus.signedOut;
      return;
    }
    await ref.read(authRepositoryProvider).logout();
    state = AuthStatus.signedOut; // the router sends the user back to Welcome
  }

  /// Called by the HTTP layer when the refresh token no longer works.
  void expire() => state = AuthStatus.signedOut;

  void enterDemoMode() {
    ref.read(demoModeProvider.notifier).state = true;
    state = AuthStatus.signedIn;
  }

  void _signedIn() {
    state = AuthStatus.signedIn;
    ref.read(deviceRepositoryProvider).registerPushToken(); // fire and forget
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthStatus>(AuthController.new);
