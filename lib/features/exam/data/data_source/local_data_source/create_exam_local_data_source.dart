import 'package:catalyst/core/databases/cache/constant.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:hive/hive.dart';

abstract class CreateExamLocalDataSource {
  // questions
  Future<void> addQuestion(QuestionModelHive question);
  Future<void> updateQuestion(QuestionModelHive question);
  Future<void> deleteQuestion(String questionId);
  Future<List<QuestionModelHive>> loadQuestions();
  Future<void> clearQuestions();

  // exam info
  Future<ExamInfo?> loadExamInfo();
  Future<void> saveExamInfo(ExamInfo examInfo);
  Future<void> clearExamInfo();
}

class CreateExamLocalDataSourceImpl implements CreateExamLocalDataSource {
  CreateExamLocalDataSourceImpl();

  final Box<QuestionModelHive> _questionsBox = Hive.box<QuestionModelHive>(
    Constant.questionsKey,
  );
  final Box<ExamInfo> _examInfoBox = Hive.box<ExamInfo>(Constant.examInfoKey);

  // ===================== questions =====================

  // save question in hive by id
  @override
  Future<void> addQuestion(QuestionModelHive question) async {
    await _questionsBox.put(question.id, question);
  }

  // update question in hive by id
  @override
  Future<void> updateQuestion(QuestionModelHive question) async {
    await _questionsBox.put(question.id, question);
  }

  // delete question from hive by id
  @override
  Future<void> deleteQuestion(String questionId) async {
    await _questionsBox.delete(questionId);
  }

  // load all questions from hive
  @override
  Future<List<QuestionModelHive>> loadQuestions() async {
    return _questionsBox.values.toList();
  }

  // clear all questions from hive
  @override
  Future<void> clearQuestions() async {
    await _questionsBox.clear();
  }

  // ===================== exam info =====================

  // save exam info in hive by key
  @override
  Future<void> saveExamInfo(ExamInfo examInfo) async {
    await _examInfoBox.put(Constant.examInfoKey, examInfo);
  }

  // load exam info from hive by key
  @override
  Future<ExamInfo?> loadExamInfo() async {
    return _examInfoBox.get(Constant.examInfoKey);
  }

  // clear exam info from hive by key
  @override
  Future<void> clearExamInfo() async {
    await _examInfoBox.clear();
  }
}
