import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/domain/quiz_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalQuizRepository implements QuizRepository {
  LocalQuizRepository({
    required SharedPreferences preferences,
    AssetBundle? assetBundle,
  })  : _preferences = preferences,
        _assetBundle = assetBundle ?? rootBundle;

  static const String questionsAssetPath = 'assets/data/questions.json';
  static const String _draftStorageKey = 'it_quiz_active_draft_v1';
  static const String _historyStorageKey = 'it_quiz_history_v1';
  static const int _maxHistoryEntries = 50;

  final SharedPreferences _preferences;
  final AssetBundle _assetBundle;
  List<QuizQuestion>? _cachedQuestions;

  @override
  Future<List<QuizQuestion>> loadQuestions() async {
    if (_cachedQuestions != null) {
      return _cachedQuestions!;
    }
    final raw = await _assetBundle.loadString(questionsAssetPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    final questions = decoded
        .map((item) => QuizQuestion.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    _cachedQuestions = questions;
    return questions;
  }

  @override
  Future<QuizDraft?> loadDraft() async {
    final raw = _preferences.getString(_draftStorageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final draft = QuizDraft.fromJson(decoded);
      if (draft.selectedAnswers.isEmpty) {
        return null;
      }
      return draft;
    } on FormatException {
      await _preferences.remove(_draftStorageKey);
      return null;
    }
  }

  @override
  Future<void> saveDraft(QuizDraft draft) async {
    await _preferences.setString(_draftStorageKey, jsonEncode(draft.toJson()));
  }

  @override
  Future<void> clearDraft() async {
    await _preferences.remove(_draftStorageKey);
  }

  @override
  Future<List<QuizAttemptResult>> loadHistory() async {
    final raw = _preferences.getString(_historyStorageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => QuizAttemptResult.fromJson(item as Map<String, dynamic>),
          )
          .toList(growable: false);
    } on FormatException {
      await _preferences.remove(_historyStorageKey);
      return const [];
    }
  }

  @override
  Future<void> saveAttempt(QuizAttemptResult attempt) async {
    final existing = await loadHistory();
    final updated = [attempt, ...existing].take(_maxHistoryEntries).toList();
    await _preferences.setString(
      _historyStorageKey,
      jsonEncode(updated.map((item) => item.toJson()).toList()),
    );
  }

  @override
  Future<void> clearHistory() async {
    await _preferences.remove(_historyStorageKey);
  }
}
