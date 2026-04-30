import 'package:flutter/material.dart';
import 'package:catalyst/core/utils/app_colors.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard({
    super.key,
    required this.question,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  final QuestionModelHive question;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String get typeLabel {
    switch (question.type) {
      case QuestionType.mcq:
        return 'MCQ';
      case QuestionType.shortAnswer:
        return 'Short Answer';
      case QuestionType.trueFalse:
        return 'True/False';
    }
  }

  String get sourceLabel {
    switch (question.source) {
      case QuestionSource.manual:
        return 'Manual';
      case QuestionSource.ai:
        return 'AI';
      case QuestionSource.bank:
        return 'Bank';
    }
  }

  Color get sourceColor {
    switch (question.source) {
      case QuestionSource.manual:
        return Colors.orange;
      case QuestionSource.ai:
        return Colors.purple;
      case QuestionSource.bank:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.color3,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // type + actions
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.color1,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: CustomText(
                      text: typeLabel,
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: sourceColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: sourceColor, width: 0.8),
                    ),
                    child: CustomText(
                      text: sourceLabel,
                      color: sourceColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(
                      Icons.edit,
                      size: 20,
                      color: AppColors.color1,
                    ),
                  ),
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline,
                      size: 22,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          CustomText(
            text: "Q${index + 1}: ${question.text}",
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CustomText(
                text: 'Answer: ',
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              Expanded(child: CustomText(text: question.answer, fontSize: 13)),
            ],
          ),
        ],
      ),
    );
  }
}
