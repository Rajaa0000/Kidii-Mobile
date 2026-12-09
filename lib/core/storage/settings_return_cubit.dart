import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kidiimobile/core/storage/settings_return_state.dart';

class SettingsReturnCubit extends Cubit<bool> {
  SettingsReturnCubit() : super(false);

  Future<void> prepare({required bool demoMode}) async {
    await persistSettingsReturnState(demoMode: demoMode);
    if (!isClosed) emit(true);
  }

  Future<void> consume() async {
    if (state) emit(false);
    await clearSettingsReturnState();
  }
}
