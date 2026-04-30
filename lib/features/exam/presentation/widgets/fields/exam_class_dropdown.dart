import 'package:catalyst/features/my%20classes/data/models/get_my_classes.dart';
import 'package:catalyst/features/exam/presentation/widgets/exam_dropdown.dart';
import 'package:flutter/material.dart';
import '../components/exam_label.dart';

class ExamClassDropdown extends StatelessWidget {
  const ExamClassDropdown({
    super.key,
    required this.availableClasses,
    required this.selectedClass,
    required this.onChanged,
  });

  final List<Lesson> availableClasses;
  final Lesson? selectedClass;
  final ValueChanged<Lesson?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExamLabel(text: 'Select Class'),
        ExamDropdown(
          child: DropdownButtonHideUnderline(
            child: DropdownButtonFormField<Lesson>(
              value: availableClasses.any((c) => c.id == selectedClass?.id)
                  ? availableClasses.firstWhere(
                      (c) => c.id == selectedClass?.id,
                    )
                  : null,
              hint: const Text('Select Class'),
              isExpanded: true,
              style: const TextStyle(color: Colors.black),
              items: availableClasses
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.subject, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: onChanged,
              dropdownColor: Colors.white,
              validator: (value) =>
                  value == null ? 'Please select a class' : null,
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
