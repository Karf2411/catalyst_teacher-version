import 'package:flutter/material.dart';
import 'package:catalyst/core/utils/app_colors.dart';
import 'package:catalyst/core/widgets/custom_text.dart';

class AddQuestionActionsSection extends StatelessWidget {
  const AddQuestionActionsSection({
    super.key,
    required this.isEditing,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool isEditing;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: onCancel,
          child: const CustomText(text: "Cancel"),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.color1,
          ),
          onPressed: onSubmit,
          child: CustomText(
            text: isEditing ? "Update" : "Add",
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
