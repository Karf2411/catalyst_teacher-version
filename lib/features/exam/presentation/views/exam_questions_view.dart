import 'package:catalyst/features/ai/presentation/cubit/ai_cubit.dart';
import 'package:catalyst/features/ai/presentation/sheets/generate_ai_questions_sheet.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_action.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_sheet.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_cubit.dart';
import 'package:catalyst/features/question_bank/presentation/sheets/question_bank_sheet.dart';
import 'package:catalyst/core/utils/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:catalyst/core/utils/routs.dart';
import 'package:catalyst/core/widgets/app_bar.dart';
import 'package:catalyst/core/widgets/base_scaffold.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_questions_cubit/create_exam_questions_cubit.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_questions_cubit/create_exam_questions_state.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/questions_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/create_exam_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_dialog.dart';

class ExamQuestionsPage extends StatefulWidget {
  final int? defaultPoints;
  const ExamQuestionsPage({super.key, this.defaultPoints});

  @override
  State<ExamQuestionsPage> createState() => _ExamQuestionsPageState();
}

class _ExamQuestionsPageState extends State<ExamQuestionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateExamQuestionsCubit>().loadQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CreateExamQuestionsCubit, CreateExamQuestionsState>(
      listener: (context, state) {
        if (state is CreateExamQuestionsFinalSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          GoRouter.of(context).go(Routs.root);
        } else if (state is CreateExamQuestionsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        // Collect data from state
        List<Question> questions = [];
        String classId = ''; // This was examId/examInfo.classId
        int? defaultPoints = widget.defaultPoints;

        if (state is CreateExamQuestionsLoaded) {
          questions = state.questions;
        }

        // Logic for actions (moved from View callbacks)
        final cubit = context.read<CreateExamQuestionsCubit>();

        return Stack(
          children: [
            BaseScaffold(
              appBar: CustomAppBar(
                title: 'Questions',
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      AddQuestionSection(
                        onAddQuestionPressed: () => _onAddQuestionPressed(
                          context,
                          classId,
                          defaultPoints,
                        ),
                      ),
                      const SizedBox(height: 16),
                      QuestionsSection(
                        questions: questions,
                        onEdit: (index) => _handleEdit(index, questions),
                        onDelete: (index) =>
                            cubit.deleteQuestion(questions[index].id),
                      ),
                      const SizedBox(height: 24),
                      CreateExamSection(onCreateExam: () => cubit.submitExam()),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
            if (state is CreateExamQuestionsLoading)
              Container(
                color: Colors.black54,
                child: const Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    );
  }

  Future<void> _onAddQuestionPressed(
    BuildContext context,
    String examId,
    int? defaultPoints,
  ) async {
    final action = await showModalBottomSheet<AddQuestionAction>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) => const AddQuestionSheet(),
    );

    if (!mounted || action == null) return;

    switch (action) {
      case AddQuestionAction.manual:
        await _showManualAddDialog(context, defaultPoints);
        break;
      case AddQuestionAction.ai:
        await _showAiGenerationSheet(context, examId);
        break;
      case AddQuestionAction.bank:
        await _showQuestionBankSheet(context, isGlobal: false);
        break;
      case AddQuestionAction.globalBank:
        await _showQuestionBankSheet(context, isGlobal: true);
        break;
      case AddQuestionAction.file:
        // TODO: File upload logic
        break;
    }
  }

  Future<void> _showManualAddDialog(
    BuildContext context,
    int? defaultPoints,
  ) async {
    final Question? newQuestion = await showDialog<Question>(
      context: context,
      builder: (dialogContext) => AddQuestionDialog(
        onSubmit: (q) {
          Navigator.pop(dialogContext, q);
        },
        defaultPoints: defaultPoints,
      ),
    );

    if (mounted && newQuestion != null) {
      context.read<CreateExamQuestionsCubit>().addQuestion(newQuestion);
    }
  }

  Future<void> _showAiGenerationSheet(BuildContext context, String examId) async {
    final List<Question>? aiQuestions =
        await showModalBottomSheet<List<Question>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          builder: (ctx) => BlocProvider<AiCubit>(
            create: (context) => getIt.get<AiCubit>(),
            child: GenerateAIQuestionsSheet(examId: examId),
          ),
        );

    if (mounted && aiQuestions != null && aiQuestions.isNotEmpty) {
      final cubit = context.read<CreateExamQuestionsCubit>();
      for (final q in aiQuestions) {
        cubit.addQuestion(q);
      }
    }
  }

  Future<void> _showQuestionBankSheet(
    BuildContext context, {
    required bool isGlobal,
  }) async {
    final List<Question>? bankQuestions =
        await showModalBottomSheet<List<Question>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          builder: (ctx) => BlocProvider<QuestionBankCubit>(
            create: (context) => getIt.get<QuestionBankCubit>(),
            child: QuestionBankSheet(isGlobal: isGlobal),
          ),
        );

    if (mounted && bankQuestions != null && bankQuestions.isNotEmpty) {
      final cubit = context.read<CreateExamQuestionsCubit>();
      for (final q in bankQuestions) {
        cubit.addQuestion(q);
      }
    }
  }

  Future<void> _handleEdit(int index, List<Question> questions) async {
    if (index >= 0 && index < questions.length) {
      final question = questions[index];
      final updated = await showDialog<Question>(
        context: context,
        builder: (ctx) => AddQuestionDialog(
          onSubmit: (q) => Navigator.pop(ctx, q),
          initialQuestion: question,
        ),
      );
      if (!mounted) return;
      if (updated != null) {
        context.read<CreateExamQuestionsCubit>().updateQuestion(updated);
      }
    }
  }
}
