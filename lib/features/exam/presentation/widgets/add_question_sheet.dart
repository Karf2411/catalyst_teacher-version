import 'package:catalyst/features/exam/presentation/widgets/add_question_action.dart';
import 'package:catalyst/features/exam/presentation/widgets/components/add_question_option_item.dart';
import 'package:flutter/material.dart';
import 'package:catalyst/core/widgets/custom_text.dart';

class AddQuestionSheet extends StatelessWidget {
  const AddQuestionSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomText(
            text: "Add a QuestionModelHive",
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          const SizedBox(height: 16),

          AddQuestionOptionItem(
            icon: Icons.edit_note_outlined,
            label: "Add Manually",
            onTap: () => Navigator.pop(context, AddQuestionAction.manual),
          ),
          AddQuestionOptionItem(
            icon: Icons.upload_file_outlined,
            label: "Upload from File",
            onTap: () => Navigator.pop(context, AddQuestionAction.file),
          ),
          AddQuestionOptionItem(
            icon: Icons.folder_special_outlined,
            label: "Choose from My QuestionModelHive Bank",
            onTap: () => Navigator.pop(context, AddQuestionAction.bank),
          ),
          AddQuestionOptionItem(
            icon: Icons.public,
            label: "Choose from Global QuestionModelHive Bank",
            onTap: () => Navigator.pop(context, AddQuestionAction.globalBank),
          ),
          AddQuestionOptionItem(
            icon: Icons.auto_awesome,
            label: "Generate Questions with AI",
            onTap: () => Navigator.pop(context, AddQuestionAction.ai),
          ),
        ],
      ),
    );
  }
}
