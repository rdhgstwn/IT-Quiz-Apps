import 'package:flutter_test/flutter_test.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/domain/quiz_scorer.dart';

void main() {
  List<QuizQuestion> buildSampleQuestions(int count) {
    return List.generate(
      count,
      (index) => QuizQuestion(
        id: 'q${index + 1}',
        number: index + 1,
        category: 'Dasar IT',
        prompt: 'Pertanyaan ${index + 1}',
        options: const [
          QuizOption(id: 'a', label: 'Opsi A'),
          QuizOption(id: 'b', label: 'Opsi B'),
        ],
        correctOptionId: 'a',
        explanation: 'Penjelasan ${index + 1}',
      ),
    );
  }

  group('QuizScorer.evaluate', () {
    test('returns 100 and excellent when all 20 answers are correct', () {
      final questions = buildSampleQuestions(20);
      final answers = {for (final q in questions) q.id: 'a'};

      final result = QuizScorer.evaluate(
        questions: questions,
        selectedAnswers: answers,
      );

      expect(result.score, 100);
      expect(result.correctCount, 20);
      expect(result.wrongCount, 0);
      expect(result.unansweredCount, 0);
      expect(result.grade, QuizGrade.excellent);
    });

    test('handles unanswered questions safely without throwing', () {
      final questions = buildSampleQuestions(20);

      final result = QuizScorer.evaluate(
        questions: questions,
        selectedAnswers: const {'q1': 'a', 'q2': 'b', 'q3': 'invalid_id'},
      );

      expect(result.correctCount, 1);
      expect(result.wrongCount, 1);
      expect(result.unansweredCount, 18);
      expect(result.score, 5);
      expect(result.grade, QuizGrade.needsPractice);
    });

    test('classifies grade boundaries accurately at 80 and 60', () {
      final questions = buildSampleQuestions(20);

      final score80 = QuizScorer.evaluate(
        questions: questions,
        selectedAnswers: {
          for (var i = 0; i < 16; i++) questions[i].id: 'a',
        },
      );
      expect(score80.score, 80);
      expect(score80.grade, QuizGrade.excellent);

      final score60 = QuizScorer.evaluate(
        questions: questions,
        selectedAnswers: {
          for (var i = 0; i < 12; i++) questions[i].id: 'a',
        },
      );
      expect(score60.score, 60);
      expect(score60.grade, QuizGrade.good);

      final score55 = QuizScorer.evaluate(
        questions: questions,
        selectedAnswers: {
          for (var i = 0; i < 11; i++) questions[i].id: 'a',
        },
      );
      expect(score55.score, 55);
      expect(score55.grade, QuizGrade.needsPractice);
    });
  });

  group('QuizScorer.unansweredQuestionNumbers', () {
    test('returns exact question numbers that have no valid selection', () {
      final questions = buildSampleQuestions(4);
      final missing = QuizScorer.unansweredQuestionNumbers(
        questions: questions,
        selectedAnswers: const {'q1': 'a', 'q3': 'b'},
      );
      expect(missing, [2, 4]);
    });
  });
}
