import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_quiz/core/theme/app_colors.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/core/utils/date_formatter.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';
import 'package:it_quiz/features/quiz/presentation/quiz_providers.dart';
import 'package:it_quiz/shared/widgets/app_state_view.dart';
import 'package:it_quiz/shared/widgets/responsive_container.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(quizHistoryProvider);
    final hasItems = historyAsync.valueOrNull?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Skor'),
        actions: [
          if (hasItems)
            IconButton(
              tooltip: 'Hapus semua riwayat',
              onPressed: () => _confirmClearHistory(context, ref),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      body: ResponsiveContainer(
        child: historyAsync.when(
          loading: () =>
              const AppLoadingView(message: 'Memuat riwayat skor...'),
          error: (_, __) => AppErrorView(
            message: 'Riwayat skor gagal dibaca dari penyimpanan lokal.',
            onRetry: () => ref.invalidate(quizHistoryProvider),
          ),
          data: (history) {
            if (history.isEmpty) {
              return AppEmptyView(
                icon: Icons.history_toggle_off_rounded,
                title: 'Belum ada riwayat kuis',
                description:
                    'Selesaikan satu sesi kuis untuk menyimpan skor dan melihat pembahasannya di sini.',
                actionLabel: 'Mulai Kuis Pertama',
                onAction: () async {
                  await ref.read(quizSessionProvider.notifier).startFresh();
                  if (context.mounted) {
                    context.pushReplacement('/quiz');
                  }
                },
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              itemCount: history.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSpacing.sm),
              itemBuilder: (_, index) {
                final attempt = history[index];
                return _HistoryTile(
                  attempt: attempt,
                  onTap: () => context.push('/result', extra: attempt),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _confirmClearHistory(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text(
          'Seluruh catatan skor kuis tersimpan di perangkat ini akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await ref.read(quizHistoryProvider.notifier).clearAll();
    }
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.attempt,
    required this.onTap,
  });

  final QuizAttemptResult attempt;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final semantic = context.semanticColors;
    final textTheme = context.textTheme;

    final scoreBg = switch (attempt.grade) {
      QuizGrade.excellent => semantic.successContainer,
      QuizGrade.good => semantic.warningContainer,
      QuizGrade.needsPractice => colorScheme.errorContainer,
    };
    final scoreFg = switch (attempt.grade) {
      QuizGrade.excellent => semantic.onSuccessContainer,
      QuizGrade.good => semantic.onWarningContainer,
      QuizGrade.needsPractice => colorScheme.onErrorContainer,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scoreBg,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Text(
                  '${attempt.score}',
                  style: textTheme.titleLarge?.copyWith(
                    color: scoreFg,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attempt.grade.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Benar ${attempt.correctCount}/${attempt.totalQuestions} • '
                      '${DateFormatter.formatDateTime(attempt.completedAt)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
