import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:flutter/material.dart';

class ExamLabel extends StatelessWidget {
  const ExamLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: CustomText(text: text, fontWeight: FontWeight.w600),
    );
  }
}
