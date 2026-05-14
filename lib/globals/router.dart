import 'package:go_router/go_router.dart';
import 'package:allflow/pages/onboarding_page.dart';
import 'package:allflow/pages/login_page.dart';
import 'package:allflow/pages/main_navigation_holder.dart';
import 'package:nowa_runtime/nowa_runtime.dart';

@NowaGenerated()
final GoRouter appRouter = GoRouter(
  initialLocation: '/onboarding',
  routes: [
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingPage(),
    ),
    GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
    GoRoute(
      path: '/',
      builder: (context, state) => const MainNavigationHolder(),
    ),
  ],
);
