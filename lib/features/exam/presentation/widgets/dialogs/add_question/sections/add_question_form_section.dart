import 'package:catalyst/core/widgets/custom_textformfield.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/core/utils/vlidation.dart';
import 'package:flutter/material.dart';

class AddQuestionFormSection extends StatelessWidget {
  const AddQuestionFormSection({
    super.key,
    required this.questionController,
    required this.pointsController,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final TextEditingController questionController;
  final TextEditingController pointsController;
  final QuestionType selectedType;
  final ValueChanged<QuestionType?> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomTextformfield(
          hintText: "QuestionModelHive",
          controller: questionController,
          validator: Validation.validateQuestion,
        ),
        const SizedBox(height: 12),
        CustomTextformfield(
          hintText: "Points",
          controller: pointsController,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) return "Required";
            if (int.tryParse(value) == null) return "Invalid number";
            return null;
          },
        ),
        const SizedBox(height: 24),
        DropdownButtonFormField<QuestionType>(
          value: selectedType,
          items: const [
            DropdownMenuItem(value: QuestionType.mcq, child: Text('MCQ')),
            DropdownMenuItem(
              value: QuestionType.shortAnswer,
              child: Text('Short Answer'),
            ),
            DropdownMenuItem(
              value: QuestionType.trueFalse,
              child: Text('True/False'),
            ),
          ],
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFDCDEE1),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: onTypeChanged,
        ),
      ],
    );
  }
}
