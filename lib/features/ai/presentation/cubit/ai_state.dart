import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class AiState {}

class AiInitial extends AiState {}

class AiLoading extends AiState {}

class AiSuccess extends AiState {
  final List<Question> questions;
  AiSuccess(this.questions);
}

class AiError extends AiState {
  final String message;
  AiError(this.message);
}
