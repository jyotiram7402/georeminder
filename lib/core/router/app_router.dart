import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/dashboard/presentation/screens/home_screen.dart';
import '../../features/locations/presentation/screens/location_search_screen.dart';
import '../../features/locations/presentation/screens/map_picker_screen.dart';
import '../../features/reminders/domain/entities/reminder_entity.dart';
import '../../features/reminders/presentation/screens/create_reminder_screen.dart';
import '../../features/reminders/presentation/screens/reminder_detail_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import 'routes.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = GoRouterRefreshStream(
    ref.watch(authRepositoryProvider).authStateChanges(),
  );
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: refresh,
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final loc = state.matchedLocation;

      final isAuthRoute = loc == AppRoutes.login ||
          loc == AppRoutes.register ||
          loc == AppRoutes.forgotPassword;
      final isSplash = loc == AppRoutes.splash;

      return authState.when(
        data: (user) {
          if (user == null) {
            if (isAuthRoute || isSplash) return null;
            return AppRoutes.login;
          }
          if (isAuthRoute || isSplash) return AppRoutes.dashboard;
          return null;
        },
        loading: () => null,
        error: (_, __) => isAuthRoute ? null : AppRoutes.login,
      );
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (_, __) =>
                _noTransition(const HomeTabContainer(tab: HomeTab.dashboard)),
          ),
          GoRoute(
            path: AppRoutes.reminders,
            pageBuilder: (_, __) =>
                _noTransition(const HomeTabContainer(tab: HomeTab.reminders)),
          ),
          GoRoute(
            path: AppRoutes.search,
            pageBuilder: (_, __) =>
                _noTransition(const HomeTabContainer(tab: HomeTab.search)),
          ),
          GoRoute(
            path: AppRoutes.profile,
            pageBuilder: (_, __) =>
                _noTransition(const HomeTabContainer(tab: HomeTab.profile)),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.createReminder,
        builder: (_, state) {
          final extra = state.extra;
          ReminderEntity? existing;
          if (extra is ReminderEntity) existing = extra;
          return CreateReminderScreen(existing: existing);
        },
      ),
      GoRoute(
        path: AppRoutes.reminderDetail,
        builder: (_, state) {
          final id = state.pathParameters['id']!;
          return ReminderDetailScreen(reminderId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.mapPicker,
        builder: (_, state) {
          final extra = state.extra;
          double? lat;
          double? lon;
          if (extra is Map) {
            lat = (extra['lat'] as num?)?.toDouble();
            lon = (extra['lon'] as num?)?.toDouble();
          }
          return MapPickerScreen(initialLat: lat, initialLon: lon);
        },
      ),
      GoRoute(
        path: AppRoutes.locationSearch,
        builder: (_, __) => const LocationSearchScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
    ],
  );
});

CustomTransitionPage<void> _noTransition(Widget child) {
  return CustomTransitionPage<void>(
    child: child,
    transitionDuration: Duration.zero,
    reverseTransitionDuration: Duration.zero,
    transitionsBuilder: (_, __, ___, c) => c,
  );
}

/// Bridges a [Stream] to a [Listenable] so GoRouter re-evaluates redirects
/// whenever authentication state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
