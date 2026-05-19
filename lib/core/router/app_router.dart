import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/navigation/presentation/pages/main_navigation_holder.dart';
import 'package:allflow/features/onboarding/presentation/pages/permission_guide_page.dart';
import 'package:allflow/features/tasks/presentation/pages/review_drafts_page.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

GoRouter createAppRouter(AuthStateNotifier authNotifier) {
  return GoRouter(
    initialLocation: '/onboarding',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final signedIn = Supabase.instance.client.auth.currentSession != null;
      final location = state.matchedLocation;
      const publicPaths = {'/onboarding', '/login', '/register'};

      if (signedIn && publicPaths.contains(location)) {
        return '/';
      }

      if (!signedIn && location == '/') {
        return '/onboarding';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const OnboardingPage(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const LoginPage(),
        ),
      ),
      GoRoute(
        path: '/register',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const RegisterPage(),
        ),
      ),
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const MainNavigationHolder(),
        ),
      ),
      GoRoute(
        path: '/permission-guide',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const PermissionGuidePage(),
        ),
      ),
      GoRoute(
        path: '/review-drafts',
        pageBuilder: (context, state) => CupertinoPage(
          key: state.pageKey,
          child: const ReviewDraftsPage(),
        ),
      ),
    ],
  );
}
