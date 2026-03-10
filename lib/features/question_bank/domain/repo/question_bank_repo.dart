import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class QuestionBankRepo {
  Future<List<Question>> getMyBankQuestions();
  Future<List<Question>> getGlobalBankQuestions();
}
