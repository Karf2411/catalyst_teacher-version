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
  final List<QuestionRequestModel> questions;

  CreateExamRequestModel({
    required this.examName,
    required this.maxGrade,
    required this.examDateTime,
    required this.durationMinutes,
    required this.defaultPoints,
    required this.examType,
    this.closingDate,
    required this.questions,
  });

  factory CreateExamRequestModel.fromDomain(
    ExamInfo info,
    List<Question> questions,
  ) {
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
      questions: questions
          .map((q) => QuestionRequestModel.fromDomain(q))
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
    };
  }
}

class QuestionRequestModel {
  final String text;
  final String type;
  final List<String>? options;
  final List<int>? correctOptionIndex;
  final int maxPoints;
  final String? correctAnswer;

  QuestionRequestModel({
    required this.text,
    required this.type,
    this.options,
    this.correctOptionIndex,
    required this.maxPoints,
    this.correctAnswer,
  });

  factory QuestionRequestModel.fromDomain(Question q) {
    final isMcq =
        q.type == QuestionType.mcq || q.type == QuestionType.trueFalse;
    return QuestionRequestModel(
      text: q.text,
      type: _mapQuestionType(q.type),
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

  static String _mapQuestionType(QuestionType type) {
    switch (type) {
      case QuestionType.mcq:
      case QuestionType.trueFalse:
        return 'MCQ';
      case QuestionType.shortAnswer:
        return 'WRITING';
    }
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
