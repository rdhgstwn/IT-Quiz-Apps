import 'package:material_ui/material_ui.dart';
import 'package:it_quiz/core/theme/app_colors.dart';
import 'package:it_quiz/core/theme/app_spacing.dart';
import 'package:it_quiz/features/quiz/domain/quiz_entities.dart';

class ReviewQuestionTile extends StatelessWidget {
  const ReviewQuestionTile({
    required this.question,
    required this.selectedOptionId,
    super.key,
  });

  final QuizQuestion question;
  final String? selectedOptionId;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.colorScheme;
    final semantic = context.semanticColors;
    final textTheme = context.textTheme;

    final selectedOption = question.optionById(selectedOptionId);
    final correctOption = question.optionById(question.correctOptionId);
    final isCorrect = selectedOptionId == question.correctOptionId;

    final statusColor = isCorrect
        ? semantic.success
        : selectedOption == null
            ? colorScheme.onSurfaceVariant
            : colorScheme.error;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isCorrect
                      ? Icons.check_circle_rounded
                      : selectedOption == null
                          ? Icons.radio_button_unchecked_rounded
                          : Icons.cancel_rounded,
                  color: statusColor,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    '${question.number}. ${question.prompt}',
                    style: textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Jawaban Anda: ${selectedOption?.label ?? 'Tidak dijawab'}',
              style: textTheme.bodyMedium?.copyWith(color: statusColor),
            ),
            if (!isCorrect && correctOption != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Kunci benar: ${correctOption.label}',
                style: textTheme.bodyMedium?.copyWith(
                  color: semantic.success,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              question.explanation,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
