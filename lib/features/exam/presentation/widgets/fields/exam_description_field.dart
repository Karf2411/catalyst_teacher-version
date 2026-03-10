import 'package:catalyst/features/exam/presentation/widgets/exam_form_field.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamDescriptionField extends StatelessWidget {
  const ExamDescriptionField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Description'),
        ExamFormField(
          controller: controller,
          hint: 'Enter a brief description of the exam',
          maxLines: 4,
          validator: (_) => null,
        ),
      ],
    );
  }
}
