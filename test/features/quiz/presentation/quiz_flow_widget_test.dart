import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:it_quiz/app/app.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/domain/quiz_repository.dart';
import 'package:it_quiz/features/quiz/presentation/quiz_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _InMemoryQuizRepository implements QuizRepository {
  _InMemoryQuizRepository(this._questions);

  final List<QuizQuestion> _questions;
  QuizDraft? _draft;
  final List<QuizAttemptResult> _history = [];

  @override
  Future<List<QuizQuestion>> loadQuestions() async => _questions;

  @override
  Future<QuizDraft?> loadDraft() async => _draft;

  @override
  Future<void> saveDraft(QuizDraft draft) async => _draft = draft;

  @override
  Future<void> clearDraft() async => _draft = null;

  @override
  Future<List<QuizAttemptResult>> loadHistory() async =>
      List<QuizAttemptResult>.unmodifiable(_history);

  @override
  Future<void> saveAttempt(QuizAttemptResult attempt) async =>
      _history.insert(0, attempt);

  @override
  Future<void> clearHistory() async => _history.clear();
}

void main() {
  const sampleQuestions = [
    QuizQuestion(
      id: 'q01',
      number: 1,
      category: 'Dasar Komputer',
      prompt: 'Input Device, Processor, dan Output Device adalah komponen ....',
      options: [
        QuizOption(id: 'a', label: 'Nama komputer'),
        QuizOption(id: 'b', label: 'Sistem komputer'),
      ],
      correctOptionId: 'b',
      explanation: 'Sistem komputer mencakup input, proses, dan output.',
    ),
    QuizQuestion(
      id: 'q02',
      number: 2,
      category: 'Perangkat Keras',
      prompt: 'Perangkat output komputer adalah ....',
      options: [
        QuizOption(id: 'a', label: 'Monitor'),
        QuizOption(id: 'b', label: 'Mouse'),
      ],
      correctOptionId: 'a',
      explanation: 'Monitor menampilkan keluaran visual.',
    ),
  ];

  Future<void> pumpApp(
    WidgetTester tester, {
    required _InMemoryQuizRepository repository,
    double textScale = 1.0,
    Size screenSize = const Size(390, 844),
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    tester.view.physicalSize = screenSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          quizRepositoryProvider.overrideWithValue(repository),
        ],
        child: MediaQuery(
          data: MediaQueryData(
            size: screenSize,
            textScaler: TextScaler.linear(textScale),
          ),
          child: const ItQuizApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('warns on unanswered questions instead of crashing and scores', (
    tester,
  ) async {
    final repo = _InMemoryQuizRepository(sampleQuestions);
    await pumpApp(tester, repository: repo);

    expect(find.text('Uji Pengetahuan Dasar IT'), findsOneWidget);

    await tester.tap(find.text('Mulai Kuis'));
    await tester.pumpAndSettle();

    // Answer only Q1, leave Q2 blank.
    await tester.tap(find.text('Sistem komputer'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Berikutnya'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kirim Jawaban'));
    await tester.pumpAndSettle();

    // Validation dialog appears instead of crashing.
    expect(find.text('1 soal belum dijawab'), findsOneWidget);

    await tester.tap(find.text('Tetap Kirim'));
    await tester.pumpAndSettle();

    expect(find.text('Hasil Kuis'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);
    expect(find.text('Benar: 1'), findsOneWidget);
    expect(find.text('Kosong: 1'), findsOneWidget);
  });

  testWidgets(
      'shows empty state on HistoryScreen and supports Dark Mode + 1.5x text scale',
      (
    tester,
  ) async {
    final repo = _InMemoryQuizRepository(sampleQuestions);
    await pumpApp(
      tester,
      repository: repo,
      textScale: 1.5,
      screenSize: const Size(360, 640),
    );

    // Switch to Dark Mode on a small phone at 1.5x text scale without overflow.
    await tester.ensureVisible(find.text('Gelap'));
    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Riwayat Skor'));
    await tester.tap(find.text('Riwayat Skor'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat kuis'), findsOneWidget);
    expect(find.text('Mulai Kuis Pertama'), findsOneWidget);
  });
}
