import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_quiz/core/theme/app_colors.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/features/quiz/presentation/quiz_providers.dart';
import 'package:it_quiz/features/quiz/presentation/widgets/quiz_navigator_sheet.dart';
import 'package:it_quiz/features/quiz/presentation/widgets/quiz_question_card.dart';
import 'package:it_quiz/shared/widgets/app_state_view.dart';
import 'package:it_quiz/shared/widgets/responsive_container.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionAsync = ref.watch(quizSessionProvider);

    return sessionAsync.when(
      loading: () => const Scaffold(
        body: AppLoadingView(message: 'Menyiapkan soal kuis...'),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Kuis IT')),
        body: AppErrorView(
          message: 'Daftar soal gagal dimuat dari penyimpanan aplikasi.',
          onRetry: () => ref.invalidate(quizSessionProvider),
        ),
      ),
      data: (session) {
        if (session.questions.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Kuis IT')),
            body: AppEmptyView(
              icon: Icons.quiz_outlined,
              title: 'Soal belum tersedia',
              description: 'Tidak ada soal yang ditemukan untuk sesi ini.',
              actionLabel: 'Kembali ke Beranda',
              onAction: () => context.go('/'),
            ),
          );
        }

        final question = session.currentQuestion;
        final progress = (session.currentIndex + 1) / session.totalQuestions;

        return PopScope(
          canPop: session.answeredCount == 0,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) {
              return;
            }
            final leave = await _confirmLeave(context, session.answeredCount);
            if (leave && context.mounted) {
              context.go('/');
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                'Soal ${session.currentIndex + 1} / ${session.totalQuestions}',
              ),
              actions: [
                TextButton.icon(
                  onPressed: () => _openNavigatorSheet(context, ref, session),
                  icon: const Icon(Icons.grid_view_rounded, size: 18),
                  label: Text(
                    '${session.answeredCount}/${session.totalQuestions}',
                  ),
                ),
              ],
            ),
            body: Column(
              children: [
                LinearProgressIndicator(value: progress, minHeight: 4),
                Expanded(
                  child: ResponsiveContainer(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.md,
                      ),
                      child: QuizQuestionCard(
                        question: question,
                        selectedOptionId: session.selectedAnswers[question.id],
                        onSelectOption: (optionId) => ref
                            .read(quizSessionProvider.notifier)
                            .selectAnswer(question.id, optionId),
                      ),
                    ),
                  ),
                ),
                _QuizBottomBar(
                  session: session,
                  onPrevious: () =>
                      ref.read(quizSessionProvider.notifier).previousQuestion(),
                  onNext: () =>
                      ref.read(quizSessionProvider.notifier).nextQuestion(),
                  onSubmit: () => _handleSubmit(context, ref, session),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openNavigatorSheet(
    BuildContext context,
    WidgetRef ref,
    QuizSessionState session,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => QuizNavigatorSheet(
        questions: session.questions,
        currentIndex: session.currentIndex,
        selectedAnswers: session.selectedAnswers,
        onSelectIndex: (index) =>
            ref.read(quizSessionProvider.notifier).goToIndex(index),
      ),
    );
  }

  Future<bool> _confirmLeave(BuildContext context, int answeredCount) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari kuis?'),
        content: Text(
          '$answeredCount jawaban Anda sudah tersimpan sebagai draf dan bisa dilanjutkan nanti.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Tetap Mengerjakan'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Simpan & Keluar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _handleSubmit(
    BuildContext context,
    WidgetRef ref,
    QuizSessionState session,
  ) async {
    final missing = session.unansweredNumbers;
    if (missing.isNotEmpty) {
      final preview = missing.take(6).join(', ');
      final suffix = missing.length > 6 ? ', dst' : '';
      final action = await showDialog<_SubmitDialogAction>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text('${missing.length} soal belum dijawab'),
          content: Text(
            'Nomor soal kosong: $preview$suffix. Soal kosong akan bernilai 0 jika tetap dikirim.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_SubmitDialogAction.jump),
              child: Text('Ke Soal ${missing.first}'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(_SubmitDialogAction.submit),
              child: const Text('Tetap Kirim'),
            ),
          ],
        ),
      );

      if (!context.mounted || action == null) {
        return;
      }
      if (action == _SubmitDialogAction.jump) {
        ref.read(quizSessionProvider.notifier).goToIndex(missing.first - 1);
        return;
      }
    }

    final result = await ref.read(quizSessionProvider.notifier).submit();
    if (result != null && context.mounted) {
      context.pushReplacement('/result', extra: result);
    }
  }
}

enum _SubmitDialogAction { jump, submit }

class _QuizBottomBar extends StatelessWidget {
  const _QuizBottomBar({
    required this.session,
    required this.onPrevious,
    required this.onNext,
    required this.onSubmit,
  });

  final QuizSessionState session;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: ResponsiveContainer(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm + 4,
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: session.isFirstQuestion ? null : onPrevious,
                  icon: const Icon(Icons.arrow_back_rounded),
                  label: const Text('Sebelumnya'),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: session.isLastQuestion
                    ? FilledButton.icon(
                        onPressed: session.isSubmitting ? null : onSubmit,
                        icon: session.isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_rounded),
                        label: const Text('Kirim Jawaban'),
                      )
                    : FilledButton.icon(
                        onPressed: onNext,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: const Text('Berikutnya'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
