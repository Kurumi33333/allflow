import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/core/router/app_routes.dart';
import 'package:allflow/dev/preview_mode.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/product_policy_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/navigation/presentation/pages/main_navigation_holder.dart';
import 'package:allflow/features/onboarding/presentation/pages/permission_guide_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:allflow/shared/navigation/app_page_route.dart';
import 'package:allflow/core/theme/app_motion.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

GoRouter createAppRouter(
  AuthStateNotifier authNotifier, {
  List<NavigatorObserver> observers = const [],
}) {
  return GoRouter(
    initialLocation: kPreviewMode ? AppRoutes.home : AppRoutes.onboarding,
    observers: observers,
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final signedIn = kPreviewMode ||
          Supabase.instance.client.auth.currentSession != null;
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
            _buildAuthPage(state, const OnboardingPage()),
      ),
      GoRoute(
        path: AppRoutes.login,
        pageBuilder: (context, state) =>
            _buildAuthPage(state, const LoginPage()),
      ),
      GoRoute(
        path: AppRoutes.register,
        pageBuilder: (context, state) =>
            _buildAuthPage(state, const RegisterPage()),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        pageBuilder: (context, state) => _buildPage(
          state,
          const ProductPolicyPage(kind: ProductPolicyKind.privacy),
        ),
      ),
      GoRoute(
        path: AppRoutes.terms,
        pageBuilder: (context, state) => _buildPage(
          state,
          const ProductPolicyPage(kind: ProductPolicyKind.terms),
        ),
      ),
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) =>
            _buildPage(state, const MainNavigationHolder()),
      ),
      GoRoute(
        path: AppRoutes.permissionGuide,
        pageBuilder: (context, state) =>
            _buildPage(state, const PermissionGuidePage()),
      ),
      GoRoute(
        path: AppRoutes.reviewDrafts,
        pageBuilder: (context, state) =>
            _buildPage(state, const ReviewDraftsPage()),
      ),
    ],
  );
}

CustomTransitionPage<void> _buildAuthPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    opaque: false,
    transitionDuration: AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return appRouteTransition(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
    child: child,
  );
}

CustomTransitionPage<void> _buildPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    opaque: false,
    transitionDuration: AppMotion.normal,
    reverseTransitionDuration: AppMotion.fast,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return appRouteTransition(
        context,
        animation,
        secondaryAnimation,
        child,
      );
    },
    child: child,
  );
}
