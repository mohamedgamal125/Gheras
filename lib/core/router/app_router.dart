import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/sheikh_home_page.dart';
import '../../features/student_home/presentation/pages/student_home_page.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _sub;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthCubit auth) {
  const publicRoutes = {'/login', '/forgot-password'};

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(auth.stream),
    redirect: (context, state) {
      final s = auth.state;
      final loc = state.matchedLocation;

      if (s is AuthInitial) return loc == '/splash' ? null : '/splash';
      if (s is AuthLoading) return null;

      if (s is Unauthenticated) {
        return publicRoutes.contains(loc) ? null : '/login';
      }

      if (s is Authenticated) {
        final home = s.user.role == UserRole.sheikh ? '/sheikh' : '/student';
        // Each role can only stay inside its own area.
        return loc.startsWith(home) ? null : home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) =>
        const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      GoRoute(path: '/sheikh', builder: (_, __) => const SheikhHomePage()),
      GoRoute(path: '/student', builder: (_, __) => const StudentHomePage()),
    ],
  );
}