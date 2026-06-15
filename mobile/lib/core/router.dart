import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/login_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/home/home_shell.dart';
import '../features/lessons/course_path_screen.dart';
import '../features/lessons/courses_screen.dart';
import '../features/lessons/lesson_player_screen.dart';
import '../features/lessons/quiz_screen.dart';
import '../features/lessons/revise_screen.dart';
import '../models/models.dart';
import '../providers.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final loggingIn = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';
      final onSplash = state.matchedLocation == '/splash';

      return auth.when(
        loading: () => onSplash ? null : '/splash',
        error: (_, __) => loggingIn ? null : '/login',
        data: (user) {
          if (user == null) {
            return loggingIn ? null : '/login';
          }
          if (onSplash || loggingIn) return '/home';
          return null;
        },
      );
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeShell()),
      GoRoute(
        path: '/stream/:id',
        builder: (_, s) => CoursesScreen(
          stream: s.extra as StreamModel,
        ),
      ),
      GoRoute(
        path: '/course/:id',
        builder: (_, s) => CoursePathScreen(
          course: s.extra as CourseModel,
        ),
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (_, s) =>
            LessonPlayerScreen(lessonId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/quiz/:courseId/:blockIndex',
        builder: (_, s) => QuizScreen(
          courseId: int.parse(s.pathParameters['courseId']!),
          blockIndex: int.parse(s.pathParameters['blockIndex']!),
        ),
      ),
      GoRoute(
        path: '/revise/:courseId',
        builder: (_, s) => ReviseScreen(
          courseId: int.parse(s.pathParameters['courseId']!),
          courseTitle: (s.extra as String?) ?? 'Revise',
        ),
      ),
    ],
  );
});
