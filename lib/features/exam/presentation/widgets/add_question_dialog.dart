import 'package:catalyst/features/exam/presentation/widgets/dialogs/add_question/sections/add_question_actions_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/dialogs/add_question/sections/add_question_form_section.dart';
import 'package:catalyst/core/widgets/custom_textformfield.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/features/exam/presentation/widgets/dialogs/add_question/sections/question_options_section.dart';
import 'package:flutter/material.dart';
import 'package:catalyst/core/widgets/custom_dialog.dart';
import 'package:catalyst/core/utils/vlidation.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

class AddQuestionDialog extends StatefulWidget {
  const AddQuestionDialog({
    super.key,
    required this.onSubmit,
    this.initialQuestion,
    this.defaultPoints,
  });

  final void Function(QuestionModelHive question) onSubmit;
  final QuestionModelHive? initialQuestion;
  final int? defaultPoints;

  bool get isEditing => initialQuestion != null;

  @override
  State<AddQuestionDialog> createState() => _AddQuestionDialogState();
}

class _AddQuestionDialogState extends State<AddQuestionDialog> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode _autoValidate = AutovalidateMode.disabled;

  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();
  final TextEditingController _pointsController = TextEditingController();
  QuestionType _selectedType = QuestionType.mcq;
  List<int> _selectedIndices = [];

  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];

  String? _optionsError;
  String? _answerExtraError;

  @override
  void initState() {
    super.initState();

    final q = widget.initialQuestion;
    if (q != null) {
      _questionController.text = q.text;
      _answerController.text = q.answer;
      _pointsController.text = q.points.toString();
      _selectedType = q.type;

      if (_selectedType == QuestionType.mcq) {
        if (q.answer.isNotEmpty) {
          _selectedIndices = q.answer
              .split(',')
              .where((s) => s.isNotEmpty)
              .map((s) => int.parse(s))
              .toList();
        }
      }

      _optionControllers.clear();

      if (_selectedType == QuestionType.mcq) {
        if (q.options != null && q.options!.isNotEmpty) {
          for (final opt in q.options!) {
            _optionControllers.add(TextEditingController(text: opt));
          }
        } else {
          _optionControllers.addAll([
            TextEditingController(),
            TextEditingController(),
          ]);
        }
      } else {
        _optionControllers.addAll([
          TextEditingController(),
          TextEditingController(),
        ]);
      }
    } else {
      _pointsController.text = widget.defaultPoints?.toString() ?? '1';
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    _answerController.dispose();
    _pointsController.dispose();
    for (final c in _optionControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomDialog(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          autovalidateMode: _autoValidate,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Align(
                alignment: Alignment.centerLeft,
                child: CustomText(
                  text: widget.isEditing
                      ? "Edit QuestionModelHive"
                      : "Add QuestionModelHive Manually",
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // Form Section (QuestionModelHive, Points, Type)
              AddQuestionFormSection(
                questionController: _questionController,
                pointsController: _pointsController,
                selectedType: _selectedType,
                onTypeChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _selectedType = v;
                    _optionsError = null;
                    _answerExtraError = null;
                    _selectedIndices.clear();

                    if (_selectedType == QuestionType.mcq &&
                        _optionControllers.isEmpty) {
                      _optionControllers.addAll([
                        TextEditingController(),
                        TextEditingController(),
                      ]);
                    }
                  });
                },
              ),

              // Options Section (Only for MCQ)
              QuestionOptionsSection(
                selectedType: _selectedType,
                optionControllers: _optionControllers,
                selectedIndices: _selectedIndices,
                optionsError: _optionsError,
                onToggleCorrect: (index) {
                  setState(() {
                    if (_selectedIndices.contains(index)) {
                      _selectedIndices.remove(index);
                    } else {
                      _selectedIndices.add(index);
                    }
                    _answerExtraError = null;
                  });
                },
                onAddOption: () {
                  setState(() {
                    _optionControllers.add(TextEditingController());
                    _optionsError = Validation.validateMcqOptions(
                      _optionControllers,
                    );
                  });
                },
                onRemoveOption: (index) {
                  setState(() {
                    _optionControllers.removeAt(index);
                    _optionsError = Validation.validateMcqOptions(
                      _optionControllers,
                    );
                  });
                },
                onOptionsChanged: (_) {
                  setState(() {
                    _optionsError = Validation.validateMcqOptions(
                      _optionControllers,
                    );
                    _answerExtraError = null;
                    final options = _optionControllers
                        .map((c) => c.text.trim())
                        .toList();
                    _answerExtraError = Validation.validateMcqAnswer(
                      _answerController.text,
                      options,
                    );
                  });
                },
              ),

              // Answer Section (For non-MCQ)
              if (_selectedType != QuestionType.mcq) ...[
                const SizedBox(height: 20),
                CustomTextformfield(
                  hintText: "Answer",
                  controller: _answerController,
                  validator: (value) {
                    if (_selectedType == QuestionType.trueFalse) {
                      return Validation.validateTrueFalseAnswer(value);
                    }
                    return Validation.validateAnswer(value);
                  },
                ),
              ],

              // Extra Error Display
              if (_answerExtraError != null) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _answerExtraError!,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],

              const SizedBox(height: 14),

              // Actions Section
              AddQuestionActionsSection(
                isEditing: widget.isEditing,
                onCancel: () => Navigator.pop(context),
                onSubmit: _onSubmitPressed,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onSubmitPressed() {
    setState(() {
      _optionsError = null;
      _answerExtraError = null;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _autoValidate = AutovalidateMode.always;
      });
      return;
    }

    final qText = _questionController.text.trim();
    final aText = _answerController.text.trim();
    List<String> options = [];

    if (_selectedType == QuestionType.mcq) {
      final optError = Validation.validateMcqOptions(_optionControllers);
      final optList = _optionControllers.map((c) => c.text.trim()).toList();

      if (optError != null) {
        setState(() {
          _optionsError = optError;
          _autoValidate = AutovalidateMode.always;
        });
        return;
      }

      if (_selectedIndices.isEmpty) {
        setState(() {
          _answerExtraError = "Please select at least one correct answer";
          _autoValidate = AutovalidateMode.always;
        });
        return;
      }

      options = optList;
    }

    final question = QuestionModelHive(
      id:
          widget.initialQuestion?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      text: qText,
      type: _selectedType,
      answer: _selectedType == QuestionType.mcq
          ? _selectedIndices.join(',')
          : aText,
      options: options,
      points: int.tryParse(_pointsController.text) ?? 1,
    );

    widget.onSubmit(question);
  }
}
