import 'dart:async';
import '../../features/memorization/domain/entities/memorization_entities.dart';
import '../../features/memorization/presentation/pages/history_page.dart';
import '../../features/memorization/presentation/pages/pick_student_page.dart';
import '../../features/memorization/presentation/pages/recitation_form_page.dart';
import '../../features/memorization/presentation/pages/session_details_page.dart';
import 'package:flutter/material.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import 'package:go_router/go_router.dart';
import '../../features/student_home/presentation/pages/student_account_page.dart';
import '../../features/student_home/presentation/pages/student_history_page.dart';
import '../../features/student_home/presentation/pages/student_shell.dart';
import '../../features/auth/domain/entities/app_user.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/auth/presentation/cubit/auth_state.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/reset_password_page.dart';
import '../../features/dashboard/presentation/pages/sheikh_home_page.dart';
import '../../features/dashboard/presentation/pages/sheikh_shell.dart';
import '../../features/groups/domain/entities/group.dart';
import '../../features/groups/presentation/pages/group_details_page.dart';
import '../../features/groups/presentation/pages/group_form_page.dart';
import '../../features/groups/presentation/pages/groups_page.dart';
import '../../features/student_home/presentation/pages/student_home_page.dart';
import '../../features/students/domain/entities/student.dart';
import '../../features/students/presentation/pages/student_form_page.dart';
import '../../features/students/presentation/pages/student_profile_page.dart';
import '../../features/students/presentation/pages/students_page.dart';
import '../../features/attendance/presentation/pages/absentees_page.dart';
import '../../features/attendance/presentation/pages/attendance_groups_page.dart';
import '../../features/attendance/presentation/pages/attendance_sheet_page.dart';
import '../../features/attendance/presentation/pages/attendance_student_page.dart';
final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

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
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(auth.stream),
    redirect: (context, state) {
      final s = auth.state;
      final loc = state.matchedLocation;

      if (s is AuthInitial) return loc == '/splash' ? null : '/splash';
      if (s is AuthLoading) return null;

      if (s is PasswordRecovery) {
        return loc == '/reset-password' ? null : '/reset-password';
      }

      if (s is Unauthenticated) {
        return publicRoutes.contains(loc) ? null : '/login';
      }

      if (s is Authenticated) {
        final home = s.user.role == UserRole.sheikh ? '/sheikh' : '/student';
        return loc.startsWith(home) ? null : home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(
        path: '/forgot-password',
        builder: (_, __) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: '/reset-password',
        builder: (_, __) => const ResetPasswordPage(),
      ),
      // Session details sit outside the shell so they open from any tab.
      GoRoute(
        path: '/student/session',
        builder: (_, state) {
          final s = state.extra;
          return s is RecitationSession
              ? SessionDetailsPage(session: s)
              : const StudentHistoryPage();
        },
      ),

      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => StudentShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/student',
              builder: (_, __) => const StudentHomePage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/student/history',
              builder: (_, __) => const StudentHistoryPage(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/student/account',
              builder: (_, __) => const StudentAccountPage(),
            ),
          ]),
        ],
      ),

      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => SheikhShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/sheikh',
              builder: (_, __) => const SheikhHomePage(),
              routes: [
                GoRoute(
                  path: 'recite',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const PickStudentPage(),
                  routes: [
                    GoRoute(
                      path: ':studentId',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final s = state.extra;
                        return s is Student
                            ? RecitationFormPage(student: s)
                            : StudentProfilePage(
                            id: state.pathParameters['studentId']!);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'history/:studentId',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, state) {
                    final s = state.extra;
                    return s is Student
                        ? HistoryPage(student: s)
                        : StudentProfilePage(
                        id: state.pathParameters['studentId']!);
                  },
                  routes: [
                    GoRoute(
                      path: 'session',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final s = state.extra;
                        return s is RecitationSession
                            ? SessionDetailsPage(session: s)
                            : StudentProfilePage(
                            id: state.pathParameters['studentId']!);
                      },
                    ),
                  ],
                ),
                GoRoute(
                  path: 'attendance',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const AttendanceGroupsPage(),
                  routes: [
                    GoRoute(
                      path: 'report',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, __) => const AbsenteesPage(),
                    ),
                    GoRoute(
                      path: 'student/:studentId',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final name = state.extra;
                        return AttendanceStudentPage(
                          studentId: state.pathParameters['studentId']!,
                          name: name is String ? name : null,
                        );
                      },
                    ),
                    GoRoute(
                      path: ':groupId',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final g = state.extra;
                        return g is Group
                            ? AttendanceSheetPage(group: g)
                            : const AttendanceGroupsPage();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/sheikh/students',
              builder: (_, __) => const StudentsPage(),
              routes: [
                GoRoute(
                  path: 'new',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const StudentFormPage(),
                ),
                GoRoute(
                  path: ':id',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, state) =>
                      StudentProfilePage(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final student = state.extra as Student?;
                        return student == null
                            ? StudentProfilePage(id: state.pathParameters['id']!)
                            : StudentFormPage(student: student);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/sheikh/groups',
              builder: (_, __) => const GroupsPage(),
              routes: [
                GoRoute(
                  path: 'new',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, __) => const GroupFormPage(),
                ),
                GoRoute(
                  path: ':id',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, state) =>
                      GroupDetailsPage(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (_, state) {
                        final group = state.extra as Group?;
                        return group == null
                            ? GroupDetailsPage(id: state.pathParameters['id']!)
                            : GroupFormPage(group: group);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
}