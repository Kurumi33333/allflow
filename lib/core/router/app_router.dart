import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/navigation/presentation/pages/main_navigation_holder.dart';
import 'package:allflow/features/onboarding/presentation/pages/permission_guide_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

GoRouter createAppRouter(AuthStateNotifier authNotifier) {
  return GoRouter(
    initialLocation: AppRoutes.onboarding,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final signedIn = Supabase.instance.client.auth.currentSession != null;
      final location = state.matchedLocation;

      if (signedIn && AppRoutes.publicAuthPaths.contains(location)) {
        return AppRoutes.home;
      }

      if (!signedIn && location == AppRoutes.home) {
        return AppRoutes.onboarding;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const OnboardingPage()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const RegisterPage()),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const MainNavigationHolder()),
      ),
      GoRoute(
        path: AppRoutes.permissionGuide,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const PermissionGuidePage()),
      ),
      GoRoute(
        path: AppRoutes.reviewDrafts,
        pageBuilder: (context, state) =>
            _buildFadePage(state, const ReviewDraftsPage()),
      ),
    ],
  );
}

CustomTransitionPage<void> _buildFadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 140),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: child,
      );
    },
  );
}
