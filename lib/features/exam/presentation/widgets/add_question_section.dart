import 'package:catalyst/core/keys/app_colors.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:flutter/material.dart';

class AddQuestionSection extends StatelessWidget {
  const AddQuestionSection({super.key, required this.onAddQuestionPressed});

  final VoidCallback onAddQuestionPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAddQuestionPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.color3,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_circle_outline, size: 26, color: AppColors.color1),
              SizedBox(height: 6),
              CustomText(
                text: 'Add QuestionModelHive',
                color: AppColors.color1,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
