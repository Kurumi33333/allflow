import 'package:allflow/core/auth/auth_state_notifier.dart';
import 'package:allflow/features/auth/presentation/pages/login_page.dart';
import 'package:allflow/features/auth/presentation/pages/onboarding_page.dart';
import 'package:allflow/features/auth/presentation/pages/register_page.dart';
import 'package:allflow/features/navigation/presentation/pages/main_navigation_holder.dart';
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
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const MainNavigationHolder(),
      ),
    ],
  );
}
