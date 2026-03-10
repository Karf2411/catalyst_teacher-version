import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/domain/repo/create_exam_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'create_exam_questions_state.dart';

class CreateExamQuestionsCubit extends Cubit<CreateExamQuestionsState> {
  final CreateExamRepo _repo;

  CreateExamQuestionsCubit(this._repo) : super(CreateExamQuestionsInitial());

  Future<void> loadQuestions() async {
    emit(CreateExamQuestionsLoading());
    final result = await _repo.loadQuestions();

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (questions) => emit(CreateExamQuestionsLoaded(questions)),
    );
  }

  Future<void> addQuestion(Question question) async {
    emit(CreateExamQuestionsLoading());
    final result = await _repo.addQuestion(question);

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (questions) => emit(CreateExamQuestionsLoaded(questions)),
    );
  }

  Future<void> updateQuestion(Question question) async {
    emit(CreateExamQuestionsLoading());
    final result = await _repo.updateQuestion(question);

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (questions) => emit(CreateExamQuestionsLoaded(questions)),
    );
  }

  Future<void> deleteQuestion(String id) async {
    emit(CreateExamQuestionsLoading());
    final result = await _repo.deleteQuestion(id);

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (questions) => emit(CreateExamQuestionsLoaded(questions)),
    );
  }

  Future<void> clearQuestions() async {
    emit(CreateExamQuestionsLoading());
    final result = await _repo.clearQuestions();

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (_) => emit(CreateExamQuestionsInitial()),
    );
  }

  Future<void> submitExam() async {
    emit(CreateExamQuestionsLoading());

    // 1. Load saved Exam Info from repository
    final infoResult = await _repo.loadExamInfo();
    ExamInfo? examInfo;
    infoResult.fold((failure) => null, (info) => examInfo = info);

    if (examInfo == null || examInfo!.classIds.isEmpty) {
      emit(CreateExamQuestionsError("Exam info is missing or incomplete"));
      return;
    }

    // 2. Load Questions from repository
    final questionsResult = await _repo.loadQuestions();
    List<Question> questions = [];
    questionsResult.fold((failure) => null, (q) => questions = q);

    if (questions.isEmpty) {
      emit(CreateExamQuestionsError("Please add at least one question"));
      return;
    }

    final lessonId = examInfo!.classIds.first;

    // 3. Call API
    final result = await _repo.createExam(lessonId, examInfo!, questions);

    result.fold(
      (failure) => emit(CreateExamQuestionsError(failure.errMessage)),
      (message) async {
        // 4. Clear Local Data on Success
        await _repo.clearExamInfo();
        await _repo.clearQuestions();
        emit(CreateExamQuestionsFinalSuccess(message));
      },
    );
  }

  void reset() {
    emit(CreateExamQuestionsInitial());
  }
}
