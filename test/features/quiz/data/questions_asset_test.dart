import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';

void main() {
  test('assets/data/questions.json contains 20 valid, typo-free questions', () {
    final raw = File('assets/data/questions.json').readAsStringSync();
    final decoded = jsonDecode(raw) as List<dynamic>;
    final questions = decoded
        .map((item) => QuizQuestion.fromJson(item as Map<String, dynamic>))
        .toList();

    expect(questions.length, 20);

    final seenIds = <String>{};
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      expect(q.number, i + 1);
      expect(seenIds.add(q.id), isTrue, reason: 'Duplicate ID: ${q.id}');
      expect(q.options.length, 4);
      expect(
        q.optionById(q.correctOptionId),
        isNotNull,
        reason: 'Missing correctOptionId for ${q.id}',
      );
      expect(q.explanation.trim().isNotEmpty, isTrue);
    }

    // Verify corrected legacy typos and answer key fixes.
    expect(
      questions[0].optionById(questions[0].correctOptionId)?.label,
      'Sistem komputer',
    );
    expect(raw, isNot(contains('Multitasting')));
    expect(raw, isNot(contains('Sqiud')));
    expect(raw, isNot(contains('Charles Babage')));
  });
}
