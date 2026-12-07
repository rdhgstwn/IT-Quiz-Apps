import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_quiz/features/history/presentation/screens/history_screen.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/presentation/screens/home_screen.dart';
import 'package:it_quiz/features/quiz/presentation/screens/quiz_screen.dart';
import 'package:it_quiz/features/quiz/presentation/screens/result_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/quiz',
        builder: (context, state) => const QuizScreen(),
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) {
          final attempt = state.extra;
          if (attempt is QuizAttemptResult) {
            return ResultScreen(attempt: attempt);
          }
          return const HomeScreen();
        },
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
    ],
  );
});
