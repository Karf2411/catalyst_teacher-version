import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class QuestionBankState {}

class QuestionBankInitial extends QuestionBankState {}

class QuestionBankLoading extends QuestionBankState {}

class QuestionBankSuccess extends QuestionBankState {
  final List<Question> questions;
  QuestionBankSuccess(this.questions);
}

class QuestionBankError extends QuestionBankState {
  final String message;
  QuestionBankError(this.message);
}
