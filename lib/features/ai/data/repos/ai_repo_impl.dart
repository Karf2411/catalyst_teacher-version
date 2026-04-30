import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/ai/data/data_sources/ai_remote_data_source.dart';
import 'package:catalyst/features/ai/domain/repo/ai_repo.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class AiRepoImpl implements AiRepo {
  final AiRemoteDataSource _aiRemoteDataSource;

  AiRepoImpl(this._aiRemoteDataSource);

  @override
  Future<Either<Failure, List<QuestionModelHive>>> generateQuestionsWithAI({
    required String examId,
    required String userMessage,
  }) async {
    try {
      final questions = await _aiRemoteDataSource.generateQuestionsWithAI(
        examId: examId,
        userMessage: userMessage,
      );
      return Right(questions);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(ServerFailure(e.toString()));
    }
  }
}
