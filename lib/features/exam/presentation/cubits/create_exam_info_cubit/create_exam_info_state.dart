import 'package:catalyst/features/exam/data/models/exam_info_model.dart';

abstract class CreateExamInfoState {}

class CreateExamInfoInitial extends CreateExamInfoState {}

class CreateExamInfoLoading extends CreateExamInfoState {}

class CreateExamInfoError extends CreateExamInfoState {
  final String message;
  CreateExamInfoError(this.message);
}

class CreateExamInfoLoaded extends CreateExamInfoState {
  final ExamInfo examInfo;
  CreateExamInfoLoaded(this.examInfo);
}

class CreateExamInfoSaved extends CreateExamInfoState {
  final String message;
  CreateExamInfoSaved(this.message);
}
