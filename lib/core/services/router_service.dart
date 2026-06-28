import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/timetable/presentation/screens/timetable_screen.dart';
import '../../features/assignments/presentation/screens/assignments_screen.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/shared/presentation/screens/shell_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Watch auth state to trigger redirect and rebuild when user logs in/out
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState == null ? '/auth' : '/',
    redirect: (context, state) {
      final isLoggedIn = ref.read(authProvider) != null;
      final isGoingToAuth = state.uri.toString() == '/auth';

      if (!isLoggedIn && !isGoingToAuth && state.uri.toString() != '/onboarding') {
        return '/auth';
      }
      if (isLoggedIn && isGoingToAuth) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/auth',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      // Shell Route for Tabbed interface
      ShellRoute(
        builder: (context, state, child) {
          return ShellScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/schedule',
            builder: (context, state) => const TimetableScreen(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const AssignmentsScreen(),
          ),
          GoRoute(
            path: '/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
    ],
  );
});
