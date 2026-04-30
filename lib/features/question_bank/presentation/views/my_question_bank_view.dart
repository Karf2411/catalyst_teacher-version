import 'package:catalyst/core/utils/app_colors.dart';
import 'package:catalyst/core/widgets/app_bar.dart';
import 'package:catalyst/core/widgets/custom_button.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_dialog.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_cubit.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Full-page view for the teacher's personal question bank.
/// Shows existing bank questions and allows adding new ones.
/// Returns the selected [QuestionModelHive] list when the teacher taps "Add Selected".
///
/// Pass a [lessonId] so newly added questions can be sent to the API.
class MyQuestionBankView extends StatefulWidget {
  final String lessonId;
  final List<QuestionModelHive> existingQuestions;
  const MyQuestionBankView({
    super.key,
    required this.lessonId,
    this.existingQuestions = const [],
  });

  @override
  State<MyQuestionBankView> createState() => _MyQuestionBankViewState();
}

class _MyQuestionBankViewState extends State<MyQuestionBankView> {
  final List<QuestionModelHive> _selected = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuestionBankCubit>().fetchMyBankQuestions(widget.lessonId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuestionBankCubit, QuestionBankState>(
      listener: (context, state) {
        if (state is AddQuestionsSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Question added to bank successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          // Refresh the list
          context.read<QuestionBankCubit>().fetchMyBankQuestions(widget.lessonId);
        } else if (state is AddQuestionsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: const Color(0xffEEEEEE),
          appBar: CustomAppBar(
            title: 'My Question Bank',
            leading: GestureDetector(
              onTap: () => Navigator.pop(context, _selected),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: AppColors.color1,
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add),
            label: const Text('Add Question'),
            onPressed: () => _showAddQuestionDialog(context),
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  // ── Question list ──────────────────────────────────────
                  Expanded(child: _buildBody(state)),

                  // ── Bottom "Add Selected" button ───────────────────────
                  if (_selected.isNotEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: CustomButton(
                        text:
                            'Add Selected Questions (${_selected.length})',
                        onPressed: () =>
                            Navigator.pop(context, _selected),
                      ),
                    ),
                ],
              ),

              // Loading overlay for add-to-bank call
              if (state is AddQuestionsLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(
                      child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody(QuestionBankState state) {
    if (state is QuestionBankLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is QuestionBankError) {
      return Center(child: CustomText(text: state.message));
    }

    if (state is QuestionBankSuccess) {
      final questions = state.questions;
      if (questions.isEmpty) {
        return _emptyState();
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        itemCount: questions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final q = questions[index];
          final isSelected = _selected.contains(q);
          final isAlreadyAdded = widget.existingQuestions.any(
            (eq) => eq.text.trim().toLowerCase() == q.text.trim().toLowerCase() && eq.type == q.type,
          );
          return _QuestionBankCard(
            question: q,
            isSelected: isSelected || isAlreadyAdded,
            isAlreadyAdded: isAlreadyAdded,
            onToggle: () {
              if (isAlreadyAdded) return;
              setState(() {
                if (isSelected) {
                  _selected.remove(q);
                } else {
                  _selected.add(q);
                }
              });
            },
          );
        },
      );
    }

    return _emptyState();
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.folder_open_outlined,
              size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          CustomText(
            text: 'No questions in your bank yet.',
            color: Colors.grey.shade500,
          ),
          const SizedBox(height: 8),
          CustomText(
            text: 'Tap the + button to add one.',
            color: Colors.grey.shade400,
            fontSize: 13,
          ),
        ],
      ),
    );
  }

  Future<void> _showAddQuestionDialog(BuildContext context) async {
    final cubit = context.read<QuestionBankCubit>();
    final QuestionModelHive? newQuestion =
        await showDialog<QuestionModelHive>(
      context: context,
      builder: (dialogContext) => AddQuestionDialog(
        onSubmit: (q) => Navigator.pop(dialogContext, q),
      ),
    );

    if (!mounted || newQuestion == null) return;

    cubit.addQuestionsToBank(
      lessonId: widget.lessonId,
      questions: [newQuestion],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Card widget
// ─────────────────────────────────────────────────────────────────────────────

class _QuestionBankCard extends StatelessWidget {
  const _QuestionBankCard({
    required this.question,
    required this.isSelected,
    required this.onToggle,
    this.isAlreadyAdded = false,
  });

  final QuestionModelHive question;
  final bool isSelected;
  final bool isAlreadyAdded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.color1.withOpacity(0.08)
            : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.color1 : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CheckboxListTile(
        value: isSelected,
        onChanged: (_) => onToggle(),
        activeColor: AppColors.color1,
        title: CustomText(
          text: question.text,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              _TypeChip(type: question.type),
              const SizedBox(width: 8),
              if (isAlreadyAdded)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const CustomText(
                    text: 'Already Added',
                    fontSize: 11,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                )
              else
                CustomText(
                  text: '${question.points ?? 1} pt',
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
            ],
          ),
        ),
        enabled: !isAlreadyAdded,
        controlAffinity: ListTileControlAffinity.trailing,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.type});
  final QuestionType type;

  @override
  Widget build(BuildContext context) {
    final label = switch (type) {
      QuestionType.mcq => 'MCQ',
      QuestionType.trueFalse => 'True/False',
      QuestionType.shortAnswer => 'Short Answer',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.color2.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: CustomText(
        text: label,
        fontSize: 11,
        color: AppColors.color2,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
