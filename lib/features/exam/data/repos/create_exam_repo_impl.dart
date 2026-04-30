import 'package:catalyst/core/errors/cache_failure.dart';
import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/exam/data/data_source/local_data_source/create_exam_local_data_source.dart';
import 'package:catalyst/features/exam/data/data_source/remote_data_source/create_exam_remote_data_source.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/domain/repo/create_exam_repo.dart';
import 'package:dartz/dartz.dart';

import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:dio/dio.dart';

class CreateExamRepoImpl implements CreateExamRepo {
  final CreateExamLocalDataSource _createExamLocalDataSource;
  final CreateExamRemoteDataSource _createExamRemoteDataSource;
  final DioService dioService;

  CreateExamRepoImpl(
    this._createExamLocalDataSource,
    this.dioService,
    this._createExamRemoteDataSource,
  );

  // ===================== Add Question =====================
  @override
  Future<Either<Failure, List<QuestionModelHive>>> addQuestion(
    QuestionModelHive question,
  ) async {
    try {
      await _createExamLocalDataSource.addQuestion(question);
      final questions = await _createExamLocalDataSource.loadQuestions();
      return Right(questions);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Update Question =====================
  @override
  Future<Either<Failure, List<QuestionModelHive>>> updateQuestion(
    QuestionModelHive updatedQuestion,
  ) async {
    try {
      await _createExamLocalDataSource.updateQuestion(updatedQuestion);
      final questions = await _createExamLocalDataSource.loadQuestions();
      return Right(questions);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Delete Question =====================
  @override
  Future<Either<Failure, List<QuestionModelHive>>> deleteQuestion(
    String questionId,
  ) async {
    try {
      await _createExamLocalDataSource.deleteQuestion(questionId);
      final questions = await _createExamLocalDataSource.loadQuestions();
      return Right(questions);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Load Questions =====================
  @override
  Future<Either<Failure, List<QuestionModelHive>>> loadQuestions() async {
    try {
      final questions = await _createExamLocalDataSource.loadQuestions();
      return Right(questions);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Clear Questions =====================
  @override
  Future<Either<Failure, void>> clearQuestions() async {
    try {
      await _createExamLocalDataSource.clearQuestions();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Save Exam Info =====================
  @override
  Future<Either<Failure, void>> saveExamInfo(ExamInfo examInfo) async {
    try {
      await _createExamLocalDataSource.saveExamInfo(examInfo);
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Load Exam Info =====================
  @override
  Future<Either<Failure, ExamInfo>> loadExamInfo() async {
    try {
      final examInfo = await _createExamLocalDataSource.loadExamInfo();
      if (examInfo != null) {
        return Right(examInfo);
      }
      return Right(ExamInfo());
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Clear Exam Info =====================
  @override
  Future<Either<Failure, void>> clearExamInfo() async {
    try {
      await _createExamLocalDataSource.clearExamInfo();
      return const Right(null);
    } catch (e) {
      return Left(CacheFailure.fromException(e));
    }
  }

  // ===================== Create Exam (API) =====================
  @override
  Future<Either<Failure, String>> createExam(
    String lessonId,
    ExamInfo examInfo,
    List<QuestionModelHive> questions,
  ) async {
    try {
      final response = await _createExamRemoteDataSource.createExam(
        lessonId,
        examInfo,
        questions,
      );
      return Right(response);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(ServerFailure(e.toString()));
    }
  }
}
