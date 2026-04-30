import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:dartz/dartz.dart';

abstract class CreateExamRepo {
  // ===== exam questions =====
  Future<Either<Failure, List<QuestionModelHive>>> loadQuestions();
  Future<Either<Failure, List<QuestionModelHive>>> addQuestion(
    QuestionModelHive question,
  );
  Future<Either<Failure, List<QuestionModelHive>>> updateQuestion(
    QuestionModelHive updatedQuestion,
  );
  Future<Either<Failure, List<QuestionModelHive>>> deleteQuestion(
    String questionId,
  );
  Future<Either<Failure, void>> clearQuestions();

  // ===== exam info =====
  Future<Either<Failure, ExamInfo>> loadExamInfo();
  Future<Either<Failure, void>> saveExamInfo(ExamInfo examInfo);
  Future<Either<Failure, void>> clearExamInfo();
  Future<Either<Failure, String>> createExam(
    String lessonId,
    ExamInfo examInfo,
    List<QuestionModelHive> questions,
  );
}
