import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';

/// Repository contract abstracting question loading and local persistence.
/// Can later be swapped with a Laravel Sanctum API + Drift implementation.
abstract interface class QuizRepository {
  Future<List<QuizQuestion>> loadQuestions();

  Future<QuizDraft?> loadDraft();
  Future<void> saveDraft(QuizDraft draft);
  Future<void> clearDraft();

  Future<List<QuizAttemptResult>> loadHistory();
  Future<void> saveAttempt(QuizAttemptResult attempt);
  Future<void> clearHistory();
}
