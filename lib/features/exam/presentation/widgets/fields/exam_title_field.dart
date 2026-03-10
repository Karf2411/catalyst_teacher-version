import 'package:catalyst/features/exam/presentation/widgets/exam_form_field.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamTitleField extends StatelessWidget {
  const ExamTitleField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Exam Title'),
        ExamFormField(
          controller: controller,
          hint: 'e.g. Mid-Term Biology Test',
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter exam title';
            }
            return null;
          },
        ),
      ],
    );
  }
}
