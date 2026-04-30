import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:dartz/dartz.dart';

abstract class AiRepo {
  Future<Either<Failure, List<QuestionModelHive>>> generateQuestionsWithAI({
    required String examId,
    required String userMessage,
  });
}
