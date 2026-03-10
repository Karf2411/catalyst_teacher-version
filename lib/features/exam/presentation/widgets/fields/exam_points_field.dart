import 'package:catalyst/features/exam/presentation/widgets/exam_form_field.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamPointsField extends StatelessWidget {
  const ExamPointsField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Def. Points'),
        ExamFormField(
          controller: controller,
          hint: '1',
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Required';
            }
            final n = int.tryParse(value.trim());
            if (n == null || n <= 0) {
              return '> 0';
            }
            return null;
          },
        ),
      ],
    );
  }
}
