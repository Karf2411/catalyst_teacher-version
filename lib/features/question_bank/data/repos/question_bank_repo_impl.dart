import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/question_bank/data/data_sources/question_bank_remote_data_source.dart';
import 'package:catalyst/features/question_bank/domain/repo/question_bank_repo.dart';

class QuestionBankRepoImpl implements QuestionBankRepo {
  final QuestionBankRemoteDataSource remoteDataSource;

  QuestionBankRepoImpl({required this.remoteDataSource});

  @override
  Future<List<QuestionModelHive>> getMyBankQuestions(String lessonId) async {
    return await remoteDataSource.getQuestionsFromBank(lessonId: lessonId);
  }

  @override
  Future<List<QuestionModelHive>> getGlobalBankQuestions() async {
    // Mocking API delay
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      QuestionModelHive(
        id: 'global_1',
        text: 'What is 5 + 7?',
        type: QuestionType.shortAnswer,
        answer: '12',
        points: 1,
      ),
    ];
  }

  @override
  Future<void> addQuestionsToBank({
    required String lessonId,
    required List<QuestionModelHive> questions,
  }) async {
    await remoteDataSource.addQuestionsToBank(
      lessonId: lessonId,
      questions: questions,
    );
  }
}

