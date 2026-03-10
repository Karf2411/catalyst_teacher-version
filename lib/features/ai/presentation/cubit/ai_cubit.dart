import 'package:catalyst/features/ai/domain/repo/ai_repo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'ai_state.dart';

class AiCubit extends Cubit<AiState> {
  final AiRepo _repo;

  AiCubit(this._repo) : super(AiInitial());

  Future<void> generateQuestionsWithAI({
    required String examId,
    required String userMessage,
  }) async {
    emit(AiLoading());
    final result = await _repo.generateQuestionsWithAI(
      examId: examId,
      userMessage: userMessage,
    );
    result.fold(
      (failure) => emit(AiError(failure.errMessage)),
      (questions) => emit(AiSuccess(questions)),
    );
  }
}
