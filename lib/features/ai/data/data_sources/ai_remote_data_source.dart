import 'package:catalyst/core/databases/api/constant.dart';
import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class AiRemoteDataSource {
  Future<List<QuestionModelHive>> generateQuestionsWithAI({
    required String examId,
    required String userMessage,
  });
}

class AiRemoteDataSourceImpl implements AiRemoteDataSource {
  final DioService dioService;

  AiRemoteDataSourceImpl(this.dioService);

  @override
  Future<List<QuestionModelHive>> generateQuestionsWithAI({
    required String examId,
    required String userMessage,
  }) async {
    final path = EndPoint.generateAIQuestions;

    final response = await dioService.post(
      path: path,
      data: {'examId': int.tryParse(examId) ?? 0, 'userMessage': userMessage},
    );

    final List<dynamic> rawList = (response is Map && response['data'] is List)
        ? response['data']
        : [];

    return List.generate(
      rawList.length,
      (i) => QuestionModelHive.fromAIJson(
        rawList[i] as Map<String, dynamic>,
        index: i,
      ),
    );
  }
}
