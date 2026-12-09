import 'package:flutter_bloc/flutter_bloc.dart';

class DemoModeCubit extends Cubit<bool> {
  DemoModeCubit({bool initialState = false}) : super(initialState);

  void enable() => emit(true);

  void disable() => emit(false);
}
