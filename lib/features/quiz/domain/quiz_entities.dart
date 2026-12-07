enum QuizGrade {
  excellent,
  good,
  needsPractice;

  String get title => switch (this) {
        QuizGrade.excellent => 'Sangat Baik!',
        QuizGrade.good => 'Bagus!',
        QuizGrade.needsPractice => 'Perlu Latihan Lagi',
      };

  String get feedback => switch (this) {
        QuizGrade.excellent =>
          'Pemahaman dasar IT Anda sudah kuat. Pertahankan hasilnya.',
        QuizGrade.good =>
          'Hasil cukup solid. Tinjau pembahasan soal yang masih keliru.',
        QuizGrade.needsPractice =>
          'Pelajari kembali pembahasan di bawah, lalu coba kerjakan ulang.',
      };

  static QuizGrade fromScore(int score) {
    if (score >= 80) {
      return QuizGrade.excellent;
    }
    if (score >= 60) {
      return QuizGrade.good;
    }
    return QuizGrade.needsPractice;
  }

  static QuizGrade fromName(String value) {
    return QuizGrade.values.firstWhere(
      (grade) => grade.name == value,
      orElse: () => QuizGrade.needsPractice,
    );
  }
}

class QuizOption {
  const QuizOption({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;

  factory QuizOption.fromJson(Map<String, dynamic> json) {
    return QuizOption(
      id: json['id'] as String,
      label: json['label'] as String,
    );
  }
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.number,
    required this.category,
    required this.prompt,
    required this.options,
    required this.correctOptionId,
    required this.explanation,
  });

  final String id;
  final int number;
  final String category;
  final String prompt;
  final List<QuizOption> options;
  final String correctOptionId;
  final String explanation;

  QuizOption? optionById(String? optionId) {
    if (optionId == null) {
      return null;
    }
    for (final option in options) {
      if (option.id == optionId) {
        return option;
      }
    }
    return null;
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>;
    return QuizQuestion(
      id: json['id'] as String,
      number: json['number'] as int,
      category: json['category'] as String,
      prompt: json['prompt'] as String,
      options: rawOptions
          .map((item) => QuizOption.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      correctOptionId: json['correctOptionId'] as String,
      explanation: json['explanation'] as String,
    );
  }
}

class QuizDraft {
  const QuizDraft({
    required this.currentIndex,
    required this.selectedAnswers,
    required this.updatedAt,
  });

  final int currentIndex;
  final Map<String, String> selectedAnswers;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() {
    return {
      'currentIndex': currentIndex,
      'selectedAnswers': selectedAnswers,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory QuizDraft.fromJson(Map<String, dynamic> json) {
    final rawAnswers =
        (json['selectedAnswers'] as Map<String, dynamic>?) ?? const {};
    return QuizDraft(
      currentIndex: (json['currentIndex'] as int?) ?? 0,
      selectedAnswers: rawAnswers.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
      updatedAt: DateTime.tryParse((json['updatedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}

class QuizAttemptResult {
  const QuizAttemptResult({
    required this.id,
    required this.completedAt,
    required this.totalQuestions,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
    required this.score,
    required this.grade,
    required this.selectedAnswers,
  });

  final String id;
  final DateTime completedAt;
  final int totalQuestions;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;
  final int score;
  final QuizGrade grade;
  final Map<String, String> selectedAnswers;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'completedAt': completedAt.toIso8601String(),
      'totalQuestions': totalQuestions,
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'unansweredCount': unansweredCount,
      'score': score,
      'grade': grade.name,
      'selectedAnswers': selectedAnswers,
    };
  }

  factory QuizAttemptResult.fromJson(Map<String, dynamic> json) {
    final rawAnswers =
        (json['selectedAnswers'] as Map<String, dynamic>?) ?? const {};
    final score = json['score'] as int;
    return QuizAttemptResult(
      id: json['id'] as String,
      completedAt: DateTime.parse(json['completedAt'] as String),
      totalQuestions: json['totalQuestions'] as int,
      correctCount: json['correctCount'] as int,
      wrongCount: json['wrongCount'] as int,
      unansweredCount: json['unansweredCount'] as int,
      score: score,
      grade: QuizGrade.fromName((json['grade'] as String?) ?? ''),
      selectedAnswers: rawAnswers.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    );
  }
}
