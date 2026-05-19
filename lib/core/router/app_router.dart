import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/splash/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/profile_setup/profile_setup_screen.dart';
import '../../features/main_shell/main_shell.dart';
import '../../features/home/home_screen.dart';
import '../../features/home/full_log_screen.dart';
import '../../features/analytics/analytics_screen.dart';
import '../../features/reminders/reminders_screen.dart';
import '../../features/achievements/achievements_screen.dart';
import '../../features/profile/profile_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionsBuilder: _fadeTransition,
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder: _slideTransition,
        ),
      ),
      GoRoute(
        path: AppRoutes.profileSetup,
        name: 'profile-setup',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const ProfileSetupScreen(),
          transitionsBuilder: _slideTransition,
        ),
      ),
      // Full log — outside shell (push/pop navigation)
      GoRoute(
        path: AppRoutes.log,
        name: 'log',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const FullLogScreen(),
          transitionsBuilder: _slideUpTransition,
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            name: 'home',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const HomeScreen()),
          ),
          GoRoute(
            path: AppRoutes.analytics,
            name: 'analytics',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const AnalyticsScreen()),
          ),
          GoRoute(
            path: AppRoutes.reminders,
            name: 'reminders',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const RemindersScreen()),
          ),
          GoRoute(
            path: AppRoutes.achievements,
            name: 'achievements',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const AchievementsScreen()),
          ),
          GoRoute(
            path: AppRoutes.profile,
            name: 'profile',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const ProfileScreen()),
          ),
        ],
      ),
    ],
  );
});

class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String profileSetup = '/profile-setup';
  static const String home = '/home';
  static const String analytics = '/analytics';
  static const String reminders = '/reminders';
  static const String achievements = '/achievements';
  static const String profile = '/profile';
  static const String log = '/log';
}

Widget _fadeTransition(BuildContext ctx, Animation<double> a,
    Animation<double> sa, Widget child) =>
    FadeTransition(opacity: a, child: child);

Widget _slideTransition(BuildContext ctx, Animation<double> a,
    Animation<double> sa, Widget child) =>
    SlideTransition(
      position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: child,
    );

Widget _slideUpTransition(BuildContext ctx, Animation<double> a,
    Animation<double> sa, Widget child) =>
    SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
          .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
      child: child,
    );
