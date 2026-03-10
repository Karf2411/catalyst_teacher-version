import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class CreateExamQuestionsState {}

class CreateExamQuestionsInitial extends CreateExamQuestionsState {}

class CreateExamQuestionsLoading extends CreateExamQuestionsState {}

class CreateExamQuestionsError extends CreateExamQuestionsState {
  final String message;
  CreateExamQuestionsError(this.message);
}

class CreateExamQuestionsLoaded extends CreateExamQuestionsState {
  final List<Question> questions;
  CreateExamQuestionsLoaded(this.questions);
}

class CreateExamQuestionsFinalSuccess extends CreateExamQuestionsState {
  final String message;
  CreateExamQuestionsFinalSuccess(this.message);
}
