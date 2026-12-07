import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';

/// Single Source of Truth for quiz scoring.
/// Evaluates answers exclusively by typed `optionId` and handles missing or
/// unanswered questions safely without throwing null errors.
abstract final class QuizScorer {
  static QuizAttemptResult evaluate({
    required List<QuizQuestion> questions,
    required Map<String, String> selectedAnswers,
    DateTime? completedAt,
    String? attemptId,
  }) {
    final timestamp = completedAt ?? DateTime.now();
    var correctCount = 0;
    var wrongCount = 0;
    var unansweredCount = 0;
    final sanitizedAnswers = <String, String>{};

    for (final question in questions) {
      final selectedOptionId = selectedAnswers[question.id];
      if (selectedOptionId == null || selectedOptionId.isEmpty) {
        unansweredCount++;
        continue;
      }

      final isValidOption = question.optionById(selectedOptionId) != null;
      if (!isValidOption) {
        unansweredCount++;
        continue;
      }

      sanitizedAnswers[question.id] = selectedOptionId;
      if (selectedOptionId == question.correctOptionId) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    final totalQuestions = questions.length;
    final score = totalQuestions == 0
        ? 0
        : ((correctCount / totalQuestions) * 100).round();

    return QuizAttemptResult(
      id: attemptId ?? 'attempt_${timestamp.microsecondsSinceEpoch}',
      completedAt: timestamp,
      totalQuestions: totalQuestions,
      correctCount: correctCount,
      wrongCount: wrongCount,
      unansweredCount: unansweredCount,
      score: score,
      grade: QuizGrade.fromScore(score),
      selectedAnswers: Map<String, String>.unmodifiable(sanitizedAnswers),
    );
  }

  static List<int> unansweredQuestionNumbers({
    required List<QuizQuestion> questions,
    required Map<String, String> selectedAnswers,
  }) {
    final missing = <int>[];
    for (final question in questions) {
      final selected = selectedAnswers[question.id];
      if (selected == null || question.optionById(selected) == null) {
        missing.add(question.number);
      }
    }
    return missing;
  }
}
