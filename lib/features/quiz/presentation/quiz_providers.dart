import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_quiz/features/quiz/data/local_quiz_repository.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/domain/quiz_repository.dart';
import 'package:it_quiz/features/quiz/domain/quiz_scorer.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  return LocalQuizRepository(preferences: preferences);
});

final questionsProvider = FutureProvider<List<QuizQuestion>>((ref) {
  return ref.watch(quizRepositoryProvider).loadQuestions();
});

final activeDraftProvider = FutureProvider<QuizDraft?>((ref) {
  return ref.watch(quizRepositoryProvider).loadDraft();
});

class QuizSessionState {
  const QuizSessionState({
    required this.questions,
    this.currentIndex = 0,
    this.selectedAnswers = const {},
    this.isSubmitting = false,
  });

  final List<QuizQuestion> questions;
  final int currentIndex;
  final Map<String, String> selectedAnswers;
  final bool isSubmitting;

  QuizQuestion get currentQuestion => questions[currentIndex];
  int get answeredCount => selectedAnswers.length;
  int get totalQuestions => questions.length;
  bool get isFirstQuestion => currentIndex == 0;
  bool get isLastQuestion => currentIndex >= questions.length - 1;

  List<int> get unansweredNumbers => QuizScorer.unansweredQuestionNumbers(
        questions: questions,
        selectedAnswers: selectedAnswers,
      );

  QuizSessionState copyWith({
    List<QuizQuestion>? questions,
    int? currentIndex,
    Map<String, String>? selectedAnswers,
    bool? isSubmitting,
  }) {
    return QuizSessionState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedAnswers: selectedAnswers ?? this.selectedAnswers,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class QuizSessionNotifier extends AsyncNotifier<QuizSessionState> {
  @override
  Future<QuizSessionState> build() async {
    final repository = ref.watch(quizRepositoryProvider);
    final questions = await repository.loadQuestions();
    final draft = await repository.loadDraft();
    final safeIndex =
        draft == null ? 0 : draft.currentIndex.clamp(0, questions.length - 1);

    return QuizSessionState(
      questions: questions,
      currentIndex: safeIndex,
      selectedAnswers: draft?.selectedAnswers ?? const {},
    );
  }

  Future<void> startFresh() async {
    final repository = ref.read(quizRepositoryProvider);
    await repository.clearDraft();
    ref.invalidate(activeDraftProvider);
    final questions = await repository.loadQuestions();
    state = AsyncData(QuizSessionState(questions: questions));
  }

  void selectAnswer(String questionId, String optionId) {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    final updatedAnswers = Map<String, String>.from(current.selectedAnswers)
      ..[questionId] = optionId;
    final nextState = current.copyWith(selectedAnswers: updatedAnswers);
    state = AsyncData(nextState);
    unawaited(_persistDraft(nextState));
  }

  void goToIndex(int index) {
    final current = state.valueOrNull;
    if (current == null || current.questions.isEmpty) {
      return;
    }
    final clamped = index.clamp(0, current.questions.length - 1);
    final nextState = current.copyWith(currentIndex: clamped);
    state = AsyncData(nextState);
    if (nextState.selectedAnswers.isNotEmpty) {
      unawaited(_persistDraft(nextState));
    }
  }

  void nextQuestion() {
    final current = state.valueOrNull;
    if (current != null && !current.isLastQuestion) {
      goToIndex(current.currentIndex + 1);
    }
  }

  void previousQuestion() {
    final current = state.valueOrNull;
    if (current != null && !current.isFirstQuestion) {
      goToIndex(current.currentIndex - 1);
    }
  }

  Future<QuizAttemptResult?> submit() async {
    final current = state.valueOrNull;
    if (current == null || current.isSubmitting) {
      return null;
    }
    state = AsyncData(current.copyWith(isSubmitting: true));

    final result = QuizScorer.evaluate(
      questions: current.questions,
      selectedAnswers: current.selectedAnswers,
    );
    final repository = ref.read(quizRepositoryProvider);
    await repository.saveAttempt(result);
    await repository.clearDraft();

    ref.invalidate(activeDraftProvider);
    ref.invalidate(quizHistoryProvider);
    state = AsyncData(QuizSessionState(questions: current.questions));
    return result;
  }

  Future<void> _persistDraft(QuizSessionState snapshot) async {
    final repository = ref.read(quizRepositoryProvider);
    await repository.saveDraft(
      QuizDraft(
        currentIndex: snapshot.currentIndex,
        selectedAnswers: snapshot.selectedAnswers,
        updatedAt: DateTime.now(),
      ),
    );
    ref.invalidate(activeDraftProvider);
  }
}

final quizSessionProvider =
    AsyncNotifierProvider<QuizSessionNotifier, QuizSessionState>(
  QuizSessionNotifier.new,
);

class QuizHistoryNotifier extends AsyncNotifier<List<QuizAttemptResult>> {
  @override
  Future<List<QuizAttemptResult>> build() {
    return ref.watch(quizRepositoryProvider).loadHistory();
  }

  Future<void> clearAll() async {
    await ref.read(quizRepositoryProvider).clearHistory();
    state = const AsyncData([]);
  }
}

final quizHistoryProvider =
    AsyncNotifierProvider<QuizHistoryNotifier, List<QuizAttemptResult>>(
  QuizHistoryNotifier.new,
);
