import 'package:catalyst/core/di/app_scope.dart';
import 'package:catalyst/core/keys/app_colors.dart';
import 'package:catalyst/features/ai/presentation/cubit/ai_cubit.dart';
import 'package:catalyst/features/ai/presentation/sheets/generate_ai_questions_sheet.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_action.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_sheet.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_cubit.dart';
import 'package:catalyst/features/question_bank/presentation/sheets/question_bank_sheet.dart';
import 'package:catalyst/features/question_bank/presentation/views/my_question_bank_view.dart';
import 'package:catalyst/core/di/service_locator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:catalyst/core/navigation/user_router.dart';
import 'package:catalyst/core/widgets/app_bar.dart';
import 'package:catalyst/core/widgets/base_scaffold.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_questions_cubit/create_exam_questions_cubit.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_questions_cubit/create_exam_questions_state.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/questions_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/create_exam_section.dart';
import 'package:catalyst/features/exam/presentation/widgets/add_question_dialog.dart';

class ExamQuestionsPage extends StatefulWidget {
  final int? defaultPoints;
  final String? classId;
  const ExamQuestionsPage({super.key, this.defaultPoints, this.classId});

  @override
  State<ExamQuestionsPage> createState() => _ExamQuestionsPageState();
}

class _ExamQuestionsPageState extends State<ExamQuestionsPage> {
  get getIt => null;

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
          GoRouter.of(context).go(UserRouter.root);
        } else if (state is CreateExamQuestionsError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        // Collect data from state
        List<QuestionModelHive> questions = [];
        String classId = widget.classId ?? '';
        int? defaultPoints = widget.defaultPoints;

        if (state is CreateExamQuestionsLoaded) {
          questions = state.questions;
          if (classId.isEmpty) {
            classId = state.classId ?? '';
          }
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
                          questions,
                        ),
                      ),
                      if (questions.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _buildSummaryHeader(questions),
                      ],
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
    List<QuestionModelHive> currentQuestions,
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
        await _navigateToMyQuestionBank(
          context,
          lessonId: examId,
          currentQuestions: currentQuestions,
        );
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
    final QuestionModelHive? newQuestion = await showDialog<QuestionModelHive>(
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

  Future<void> _showAiGenerationSheet(
    BuildContext context,
    String examId,
  ) async {
    final List<QuestionModelHive>? aiQuestions =
        await showModalBottomSheet<List<QuestionModelHive>>(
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

  Future<void> _navigateToMyQuestionBank(
    BuildContext context, {
    required String lessonId,
    required List<QuestionModelHive> currentQuestions,
  }) async {
    final List<QuestionModelHive>? selectedQuestions =
        await Navigator.push<List<QuestionModelHive>>(
          context,
          MaterialPageRoute(
            builder: (ctx) => BlocProvider<QuestionBankCubit>(
              create: (ctx) => sl.get<QuestionBankCubit>(),
              child: MyQuestionBankView(
                lessonId: lessonId,
                existingQuestions: currentQuestions,
              ),
            ),
          ),
        );

    if (mounted && selectedQuestions != null && selectedQuestions.isNotEmpty) {
      final cubit = context.read<CreateExamQuestionsCubit>();
      for (final q in selectedQuestions) {
        cubit.addQuestion(q);
      }
    }
  }

  Future<void> _showQuestionBankSheet(
    BuildContext context, {
    required bool isGlobal,
  }) async {
    final List<QuestionModelHive>? bankQuestions =
        await showModalBottomSheet<List<QuestionModelHive>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.white,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
          ),
          builder: (ctx) => BlocProvider<QuestionBankCubit>(
            create: (context) => sl.get<QuestionBankCubit>(),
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

  Future<void> _handleEdit(int index, List<QuestionModelHive> questions) async {
    if (index >= 0 && index < questions.length) {
      final question = questions[index];
      final updated = await showDialog<QuestionModelHive>(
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

  Widget _buildSummaryHeader(List<QuestionModelHive> questions) {
    final totalPoints = questions.fold<int>(
      0,
      (sum, q) => sum + (q.points ?? 1),
    );
    final manualCount = questions
        .where((q) => q.source == QuestionSource.manual)
        .length;
    final aiCount = questions
        .where((q) => q.source == QuestionSource.ai)
        .length;
    final bankCount = questions
        .where((q) => q.source == QuestionSource.bank)
        .length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CustomText(
                text: 'Exam Overview',
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.color1.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomText(
                  text: '$totalPoints Total Pts',
                  color: AppColors.color1,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                label: 'Manual',
                count: manualCount,
                color: Colors.orange,
              ),
              _StatItem(label: 'AI', count: aiCount, color: Colors.purple),
              _StatItem(label: 'Bank', count: bankCount, color: Colors.blue),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatItem({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomText(
          text: count.toString(),
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
        CustomText(text: label, fontSize: 11, color: Colors.grey.shade600),
      ],
    );
  }
}
