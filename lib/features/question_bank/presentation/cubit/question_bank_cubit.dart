import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/question_bank/domain/repo/question_bank_repo.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuestionBankCubit extends Cubit<QuestionBankState> {
  final QuestionBankRepo _repo;

  QuestionBankCubit(this._repo) : super(QuestionBankInitial());

  Future<void> fetchMyBankQuestions(String lessonId) async {
    emit(QuestionBankLoading());
    try {
      final questions = await _repo.getMyBankQuestions(lessonId);
      emit(QuestionBankSuccess(questions));
    } catch (e) {
      emit(QuestionBankError(e.toString()));
    }
  }

  Future<void> fetchGlobalBankQuestions() async {
    emit(QuestionBankLoading());
    try {
      final questions = await _repo.getGlobalBankQuestions();
      emit(QuestionBankSuccess(questions));
    } catch (e) {
      emit(QuestionBankError(e.toString()));
    }
  }

  Future<void> addQuestionsToBank({
    required String lessonId,
    required List<QuestionModelHive> questions,
  }) async {
    emit(AddQuestionsLoading());
    try {
      await _repo.addQuestionsToBank(
        lessonId: lessonId,
        questions: questions,
      );
      emit(AddQuestionsSuccess());
    } catch (e) {
      emit(AddQuestionsError(e.toString()));
    }
  }
}

