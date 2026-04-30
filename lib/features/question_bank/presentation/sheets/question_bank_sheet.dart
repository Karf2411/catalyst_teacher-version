import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_cubit.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/core/widgets/custom_button.dart';

class QuestionBankSheet extends StatefulWidget {
  final bool isGlobal;
  final String? lessonId;
  const QuestionBankSheet({super.key, required this.isGlobal, this.lessonId});

  @override
  State<QuestionBankSheet> createState() => _QuestionBankSheetState();
}

class _QuestionBankSheetState extends State<QuestionBankSheet> {
  final List<QuestionModelHive> _selectedQuestions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.isGlobal) {
        context.read<QuestionBankCubit>().fetchGlobalBankQuestions();
      } else {
        context.read<QuestionBankCubit>().fetchMyBankQuestions(widget.lessonId ?? '');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomText(
            text: widget.isGlobal ? "Global Question Bank" : "My Question Bank",
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: BlocBuilder<QuestionBankCubit, QuestionBankState>(
              builder: (context, state) {
                if (state is QuestionBankLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is QuestionBankError) {
                  return Center(child: CustomText(text: state.message));
                } else if (state is QuestionBankSuccess) {
                  final questions = state.questions;
                  if (questions.isEmpty) {
                    return const Center(
                      child: CustomText(text: "No questions found."),
                    );
                  }
                  return ListView.builder(
                    itemCount: questions.length,
                    itemBuilder: (context, index) {
                      final q = questions[index];
                      final isSelected = _selectedQuestions.contains(q);
                      return CheckboxListTile(
                        title: CustomText(text: q.text),
                        subtitle: CustomText(
                          text: "${q.points} points | ${q.type.name}",
                        ),
                        value: isSelected,
                        onChanged: (val) {
                          setState(() {
                            if (val == true) {
                              _selectedQuestions.add(q);
                            } else {
                              _selectedQuestions.remove(q);
                            }
                          });
                        },
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: "Add Selected Questions (${_selectedQuestions.length})",
            onPressed: () {
              Navigator.pop(context, _selectedQuestions);
            },
          ),
        ],
      ),
    );
  }
}
