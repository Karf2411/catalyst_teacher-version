import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/question_bank/domain/repo/question_bank_repo.dart';

class QuestionBankRepoImpl implements QuestionBankRepo {
  @override
  Future<List<Question>> getMyBankQuestions() async {
    // Mocking API delay
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Question(
        id: 'bank_1',
        text: 'What is the capital of France?',
        type: QuestionType.mcq,
        answer: '0',
        options: ['Paris', 'London', 'Berlin', 'Madrid'],
        points: 2,
      ),
      Question(
        id: 'bank_2',
        text: 'The earth is flat.',
        type: QuestionType.trueFalse,
        answer: 'False',
        options: ['True', 'False'],
        points: 1,
      ),
    ];
  }

  @override
  Future<List<Question>> getGlobalBankQuestions() async {
    // Mocking API delay
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Question(
        id: 'global_1',
        text: 'What is 5 + 7?',
        type: QuestionType.shortAnswer,
        answer: '12',
        points: 1,
      ),
    ];
  }
}
