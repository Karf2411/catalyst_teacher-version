import 'package:catalyst/features/question_bank/domain/repo/question_bank_repo.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class QuestionBankCubit extends Cubit<QuestionBankState> {
  final QuestionBankRepo _repo;

  QuestionBankCubit(this._repo) : super(QuestionBankInitial());

  Future<void> fetchMyBankQuestions() async {
    emit(QuestionBankLoading());
    try {
      final questions = await _repo.getMyBankQuestions();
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
}
