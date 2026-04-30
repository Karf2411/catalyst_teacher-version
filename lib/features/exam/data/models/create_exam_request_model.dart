import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

class CreateExamRequestModel {
  final String examName;
  final int maxGrade;
  final String examDateTime;
  final int durationMinutes;
  final int defaultPoints;
  final String examType;
  final String? closingDate;
  final List<QuestionModelApi> questions;
  final List<int> ids;

  CreateExamRequestModel({
    required this.examName,
    required this.maxGrade,
    required this.examDateTime,
    required this.durationMinutes,
    required this.defaultPoints,
    required this.examType,
    this.closingDate,
    required this.questions,
    required this.ids,
  });

  factory CreateExamRequestModel.fromDomain(
    ExamInfo info,
    List<QuestionModelHive> questions,
  ) {
    final bankQuestions = questions
        .where((q) => q.source == QuestionSource.bank)
        .toList();
    final otherQuestions = questions
        .where((q) => q.source != QuestionSource.bank)
        .toList();

    return CreateExamRequestModel(
      examName: info.title ?? 'Untitled Exam',
      maxGrade: info.totalMarks ?? 0,
      examDateTime:
          info.scheduledAt?.toIso8601String() ??
          DateTime.now().toIso8601String(),
      durationMinutes: info.durationMinutes ?? 60,
      defaultPoints: info.defaultPoints ?? 1,
      examType: info.examType ?? 'Midterm',
      closingDate: info.closingDate?.toIso8601String(),
      questions: otherQuestions
          .map((q) => QuestionModelApi.fromDomain(q))
          .toList(),
      ids: bankQuestions
          .map((q) => int.tryParse(q.id) ?? 0)
          .where((id) => id != 0)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'examName': examName,
      'maxGrade': maxGrade,
      'examDateTime': examDateTime,
      'durationMinutes': durationMinutes,
      'defaultPoints': defaultPoints,
      'examType': examType,
      'closingDate': closingDate,
      'questions': questions.map((q) => q.toJson()).toList(),
      'bankQuestions': ids,
    };
  }
}

class QuestionModelApi {
  final String text;
  final String type;
  final List<String>? options;
  final List<int>? correctOptionIndex;
  final int maxPoints;
  final String? correctAnswer;

  QuestionModelApi({
    required this.text,
    required this.type,
    this.options,
    this.correctOptionIndex,
    required this.maxPoints,
    this.correctAnswer,
  });

  factory QuestionModelApi.fromDomain(QuestionModelHive q) {
    final isMcq =
        q.type == QuestionType.mcq || q.type == QuestionType.trueFalse;
    return QuestionModelApi(
      text: q.text,
      type: q.type.toApiString(),
      options: isMcq ? (q.options ?? []) : null,
      correctOptionIndex: isMcq
          ? q.answer
                .split(',')
                .where((s) => s.isNotEmpty)
                .map((e) => int.parse(e))
                .toList()
          : null,
      maxPoints: q.points ?? 1,
      correctAnswer: isMcq ? null : q.answer,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'type': type,
      'options': options,
      'correctOptionIndex': correctOptionIndex,
      'maxPoints': maxPoints,
      'correctAnswer': correctAnswer,
    };
  }
}
