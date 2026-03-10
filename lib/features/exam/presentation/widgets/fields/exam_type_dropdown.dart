import 'package:catalyst/features/exam/presentation/widgets/exam_dropdown.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamTypeDropdown extends StatelessWidget {
  const ExamTypeDropdown({
    super.key,
    required this.examType,
    required this.onChanged,
  });

  final String examType;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Exam Type'),
        ExamDropdown(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: examType,
              style: const TextStyle(color: Colors.black),
              items: ['Midterm', 'Final', 'Quiz']
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(
                        c,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
              dropdownColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
