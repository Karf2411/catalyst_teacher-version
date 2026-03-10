import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/presentation/widgets/mcq_options_section.dart';
import 'package:flutter/material.dart';

class QuestionOptionsSection extends StatelessWidget {
  final QuestionType selectedType;
  final List<TextEditingController> optionControllers;
  final List<int> selectedIndices;
  final String? optionsError;
  final VoidCallback onAddOption;
  final ValueChanged<int> onRemoveOption;
  final ValueChanged<int> onToggleCorrect;
  final ValueChanged<String?> onOptionsChanged;

  const QuestionOptionsSection({
    super.key,
    required this.selectedType,
    required this.optionControllers,
    required this.selectedIndices,
    this.optionsError,
    required this.onAddOption,
    required this.onRemoveOption,
    required this.onToggleCorrect,
    required this.onOptionsChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedType != QuestionType.mcq) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black26, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: McqOptionsSection(
        controllers: optionControllers,
        correctIndices: selectedIndices,
        errorText: optionsError,
        onToggleCorrect: onToggleCorrect,
        onAddOption: onAddOption,
        onRemoveOption: onRemoveOption,
        onOptionsChanged: onOptionsChanged,
      ),
    );
  }
}
