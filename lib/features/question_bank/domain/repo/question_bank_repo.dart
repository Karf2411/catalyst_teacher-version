import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class QuestionBankRepo {
  Future<List<QuestionModelHive>> getMyBankQuestions(String lessonId);
  Future<List<QuestionModelHive>> getGlobalBankQuestions();
  Future<void> addQuestionsToBank({
    required String lessonId,
    required List<QuestionModelHive> questions,
  });
}
