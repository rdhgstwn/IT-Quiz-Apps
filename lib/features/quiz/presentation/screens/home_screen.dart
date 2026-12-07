import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/features/quiz/presentation/quiz_providers.dart';
import 'package:it_quiz/features/quiz/presentation/widgets/home_cards.dart';
import 'package:it_quiz/features/settings/presentation/theme_controller.dart';
import 'package:it_quiz/shared/widgets/responsive_container.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeControllerProvider);
    final questionsAsync = ref.watch(questionsProvider);
    final draftAsync = ref.watch(activeDraftProvider);
    final historyAsync = ref.watch(quizHistoryProvider);

    final totalQuestions = questionsAsync.valueOrNull?.length ?? 20;
    final activeDraft = draftAsync.valueOrNull;
    final attemptCount = historyAsync.valueOrNull?.length ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('IT Quiz'),
        actions: [
          IconButton(
            tooltip: 'Riwayat Skor',
            onPressed: () => context.push('/history'),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HomeHeroBanner(totalQuestions: totalQuestions),
              const SizedBox(height: AppSpacing.md),
              if (activeDraft != null) ...[
                ResumeDraftCard(
                  draft: activeDraft,
                  totalQuestions: totalQuestions,
                  onResume: () => context.push('/quiz'),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              FilledButton.icon(
                onPressed: () async {
                  await ref.read(quizSessionProvider.notifier).startFresh();
                  if (context.mounted) {
                    await context.push('/quiz');
                  }
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(
                  activeDraft != null ? 'Mulai Kuis Baru' : 'Mulai Kuis',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => context.push('/history'),
                icon: const Icon(Icons.assessment_outlined),
                label: Text(
                  attemptCount > 0
                      ? 'Riwayat Skor ($attemptCount)'
                      : 'Riwayat Skor',
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ThemeSelectorCard(
                themeMode: themeMode,
                onChanged: (mode) => ref
                    .read(themeControllerProvider.notifier)
                    .setThemeMode(mode),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
