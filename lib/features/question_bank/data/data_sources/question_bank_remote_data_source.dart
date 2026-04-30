import 'package:catalyst/core/databases/api/constant.dart';
import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class QuestionBankRemoteDataSource {
  Future<List<QuestionModelHive>> getQuestionsFromBank({
    required String lessonId,
  });
  Future<void> addQuestionsToBank({
    required String lessonId,
    required List<QuestionModelHive> questions,
  });
}

class QuestionBankRemoteDataSourceImpl implements QuestionBankRemoteDataSource {
  final DioService dioService;
  QuestionBankRemoteDataSourceImpl({required this.dioService});

  @override
  Future<List<QuestionModelHive>> getQuestionsFromBank({
    required String lessonId,
  }) async {
    final response = await dioService.get(
      path: EndPoint.getQuestionBank.replaceAll('{lessonId}', lessonId),
    );

    final List data = response['data'] ?? [];
    return data.map((json) => QuestionModelHive.fromBankJson(json)).toList();
  }

  @override
  Future<void> addQuestionsToBank({
    required String lessonId,
    required List<QuestionModelHive> questions,
  }) async {
    final body = questions.map((q) => _toJson(q)).toList();
    await dioService.post(
      path: EndPoint.addQuestionToBank.replaceAll('{lessonId}', lessonId),
      data: body,
    );
  }

  Map<String, dynamic> _toJson(QuestionModelHive q) {
    // Parse answer back: MCQ stores "0" or "0,1" as correctOptionIndex
    List<int>? correctOptionIndex;
    String? answer;

    if (q.type == QuestionType.mcq || q.type == QuestionType.trueFalse) {
      correctOptionIndex = q.answer
          .split(',')
          .where((s) => s.isNotEmpty)
          .map(int.parse)
          .toList();
      answer = null;
    } else {
      correctOptionIndex = null;
      answer = q.answer.isEmpty ? null : q.answer;
    }

    return {
      'text': q.text,
      'type': q.type.toApiString(),
      'options': q.options ?? [],
      if (correctOptionIndex != null) 'correctOptionIndex': correctOptionIndex,
      'maxPoints': q.points ?? 1,
      'answer': answer,
    };
  }
}
