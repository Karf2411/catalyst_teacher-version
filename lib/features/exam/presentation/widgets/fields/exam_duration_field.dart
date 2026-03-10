import 'package:catalyst/features/exam/presentation/widgets/exam_form_field.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamDurationField extends StatelessWidget {
  const ExamDurationField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Duration (mins)'),
        ExamFormField(
          controller: controller,
          hint: 'e.g. 60',
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter duration';
            }
            final n = int.tryParse(value.trim());
            if (n == null || n <= 0) {
              return 'Duration must be a positive number';
            }
            return null;
          },
        ),
      ],
    );
  }
}
