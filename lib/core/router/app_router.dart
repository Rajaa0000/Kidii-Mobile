import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kidiimobile/core/router/main_shell.dart';
import 'package:kidiimobile/core/storage/settings_return_state.dart';
import 'package:kidiimobile/features/alerts/presentation/screens/alerts_screen.dart';
import 'package:kidiimobile/features/auth/application/providers/auth_providers.dart';
import 'package:kidiimobile/features/auth/presentation/screens/code_screen.dart';
import 'package:kidiimobile/features/auth/presentation/screens/login_screen.dart';
import 'package:kidiimobile/features/auth/presentation/screens/signup_screen.dart';
import 'package:kidiimobile/features/auth/presentation/screens/welcome_screen.dart';
import 'package:kidiimobile/features/children/presentation/screens/child_picker_screen.dart';
import 'package:kidiimobile/features/food_restrictions/presentation/screens/food_restrictions_screen.dart';
import 'package:kidiimobile/features/home/presentation/screens/home_screen.dart';
import 'package:kidiimobile/features/attendance/presentation/widgets/attendance_scaffold.dart'
    as attendance;
import 'package:kidiimobile/features/meals/presentation/widgets/meals_scaffold.dart'
    as meals;
import 'package:kidiimobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:kidiimobile/features/splash/splash_screen.dart';

const _open = ['/welcome', '/login', '/signup', '/code'];

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, __) => refresh.value++);
  ref.listen(settingsReturnPendingProvider, (_, __) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    // One place decides where the user may be: splash while checking, auth screens when signed out, app when signed in.
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      final loc = state.matchedLocation;
      if (auth == AuthStatus.unknown) {
        return loc == '/splash' ? null : '/splash';
      }
      if (auth == AuthStatus.signedOut) {
        return _open.contains(loc) ? null : '/welcome';
      }
      if (ref.read(settingsReturnPendingProvider) && loc != '/settings') {
        return '/settings';
      }
      if (loc == '/splash') {
        return '/children';
      }
      if (_open.contains(loc)) {
        return '/children';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/welcome', builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupScreen()),
      GoRoute(
          path: '/code',
          builder: (_, s) => CodeScreen(email: s.extra as String)),
      GoRoute(path: '/children', builder: (_, __) => const ChildPickerScreen()),
      // Three tabs only: a new feature is a new tile on Home, never a new tab.
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/home',
                builder: (_, __) => const HomeScreen(),
                routes: [
                  GoRoute(
                      path: 'attendance',
                      builder: (_, __) => const attendance.PresenceScreen()),
                  GoRoute(
                      path: 'meals',
                      builder: (_, __) =>
                          const meals.MealsFeatureScreen(showMeals: true)),
                  GoRoute(
                      path: 'timetable',
                      builder: (_, __) =>
                          const meals.MealsFeatureScreen(showMeals: false)),
                  GoRoute(
                      path: 'food-restrictions',
                      builder: (_, __) => const FoodRestrictionsScreen()),
                ]),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/alerts', builder: (_, __) => const AlertsScreen())
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/settings', builder: (_, __) => const SettingsScreen())
          ]),
        ],
      ),
    ],
  );
});
