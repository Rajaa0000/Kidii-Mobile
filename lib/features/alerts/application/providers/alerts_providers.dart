import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidiimobile/core/config/demo_mode.dart';

final unreadAlertsCountProvider = StateProvider.family<int, String>((ref, _) {
  return ref.watch(demoModeProvider) ? 2 : 0;
});
