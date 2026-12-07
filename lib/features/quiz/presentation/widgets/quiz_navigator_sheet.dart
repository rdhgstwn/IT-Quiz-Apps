import 'package:material_ui/material_ui.dart';
import 'package:it_quiz/core/theme/app_colors.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';

class QuizNavigatorSheet extends StatelessWidget {
  const QuizNavigatorSheet({
    required this.questions,
    required this.currentIndex,
    required this.selectedAnswers,
    required this.onSelectIndex,
    super.key,
  });

  final List<QuizQuestion> questions;
  final int currentIndex;
  final Map<String, String> selectedAnswers;
  final ValueChanged<int> onSelectIndex;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final semantic = context.semanticColors;
    final textTheme = context.textTheme;
    final answeredCount = selectedAnswers.length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Navigasi Soal ($answeredCount/${questions.length} terjawab)',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (var index = 0; index < questions.length; index++)
                  _QuestionNumberChip(
                    number: questions[index].number,
                    isCurrent: index == currentIndex,
                    isAnswered:
                        selectedAnswers.containsKey(questions[index].id),
                    colorScheme: colorScheme,
                    semantic: semantic,
                    onTap: () {
                      Navigator.of(context).pop();
                      onSelectIndex(index);
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionNumberChip extends StatelessWidget {
  const _QuestionNumberChip({
    required this.number,
    required this.isCurrent,
    required this.isAnswered,
    required this.colorScheme,
    required this.semantic,
    required this.onTap,
  });

  final int number;
  final bool isCurrent;
  final bool isAnswered;
  final ColorScheme colorScheme;
  final AppSemanticColors semantic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isCurrent
        ? colorScheme.primary
        : isAnswered
            ? semantic.successContainer
            : colorScheme.surfaceContainer;
    final foregroundColor = isCurrent
        ? colorScheme.onPrimary
        : isAnswered
            ? semantic.onSuccessContainer
            : colorScheme.onSurface;

    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: Center(
            child: Text(
              '$number',
              style: context.textTheme.labelLarge?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
