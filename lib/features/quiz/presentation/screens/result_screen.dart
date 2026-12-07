import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_quiz/core/theme/app_colors.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/core/utils/date_formatter.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/presentation/quiz_providers.dart';
import 'package:it_quiz/features/quiz/presentation/widgets/review_question_tile.dart';
import 'package:it_quiz/shared/widgets/app_state_view.dart';
import 'package:it_quiz/shared/widgets/responsive_container.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({
    required this.attempt,
    super.key,
  });

  final QuizAttemptResult attempt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final questionsAsync = ref.watch(questionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: ResponsiveContainer(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.only(top: AppSpacing.md),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ScoreSummaryCard(attempt: attempt),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => context.go('/'),
                            child: const Text('Beranda'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: FilledButton(
                            onPressed: () async {
                              await ref
                                  .read(quizSessionProvider.notifier)
                                  .startFresh();
                              if (context.mounted) {
                                context.pushReplacement('/quiz');
                              }
                            },
                            child: const Text('Ulangi Kuis'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Pembahasan Jawaban',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
            questionsAsync.when(
              loading: () => const SliverToBoxAdapter(
                child: AppLoadingView(message: 'Memuat pembahasan...'),
              ),
              error: (_, __) => SliverToBoxAdapter(
                child: AppErrorView(
                  message: 'Pembahasan soal gagal dimuat.',
                  onRetry: () => ref.invalidate(questionsProvider),
                ),
              ),
              data: (questions) => SliverPadding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xl),
                sliver: SliverList.separated(
                  itemCount: questions.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, index) {
                    final question = questions[index];
                    return ReviewQuestionTile(
                      question: question,
                      selectedOptionId: attempt.selectedAnswers[question.id],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreSummaryCard extends StatelessWidget {
  const _ScoreSummaryCard({required this.attempt});

  final QuizAttemptResult attempt;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final semantic = context.semanticColors;
    final textTheme = context.textTheme;

    final badgeBg = switch (attempt.grade) {
      QuizGrade.excellent => semantic.successContainer,
      QuizGrade.good => semantic.warningContainer,
      QuizGrade.needsPractice => colorScheme.errorContainer,
    };
    final badgeFg = switch (attempt.grade) {
      QuizGrade.excellent => semantic.onSuccessContainer,
      QuizGrade.good => semantic.onWarningContainer,
      QuizGrade.needsPractice => colorScheme.onErrorContainer,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs + 2,
              ),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                attempt.grade.title,
                style: textTheme.labelLarge?.copyWith(
                  color: badgeFg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${attempt.score}',
              style: textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.primary,
              ),
            ),
            Text(
              'dari 100 poin',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              attempt.grade.feedback,
              style: textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                _StatBadge(
                  label: 'Benar: ${attempt.correctCount}',
                  background: semantic.successContainer,
                  foreground: semantic.onSuccessContainer,
                ),
                _StatBadge(
                  label: 'Salah: ${attempt.wrongCount}',
                  background: colorScheme.errorContainer,
                  foreground: colorScheme.onErrorContainer,
                ),
                _StatBadge(
                  label: 'Kosong: ${attempt.unansweredCount}',
                  background: colorScheme.surfaceContainer,
                  foreground: colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              DateFormatter.formatDateTime(attempt.completedAt),
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 4,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text(
        label,
        style: context.textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
