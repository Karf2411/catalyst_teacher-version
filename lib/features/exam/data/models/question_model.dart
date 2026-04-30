import 'package:hive/hive.dart';

part 'question_model.g.dart';

@HiveType(typeId: 1)
enum QuestionType {
  @HiveField(0)
  mcq,

  @HiveField(1)
  shortAnswer,

  @HiveField(2)
  trueFalse,
}

@HiveType(typeId: 3)
enum QuestionSource {
  @HiveField(0)
  manual,
  @HiveField(1)
  ai,
  @HiveField(2)
  bank,
}

@HiveType(typeId: 2)
class QuestionModelHive {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String text;

  @HiveField(2)
  final QuestionType type;

  @HiveField(3)
  final String answer;

  @HiveField(4)
  final List<String>? options;

  @HiveField(5)
  final int? points;

  @HiveField(6)
  final QuestionSource source;

  QuestionModelHive({
    required this.id,
    required this.text,
    required this.type,
    required this.answer,
    this.options = const [],
    this.points = 1,
    this.source = QuestionSource.manual,
  });

  factory QuestionModelHive.fromBankJson(Map<String, dynamic> json) {
    final typeStr = json['type']?.toString().toUpperCase() ?? '';
    final QuestionType questionType;
    if (typeStr == 'MCQ') {
      questionType = QuestionType.mcq;
    } else if (typeStr == 'TRUE_FALSE') {
      questionType = QuestionType.trueFalse;
    } else {
      questionType = QuestionType.shortAnswer;
    }

    final String answer;
    if (questionType == QuestionType.mcq ||
        questionType == QuestionType.trueFalse) {
      final indices = (json['correctOptionIndex'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList();
      answer = indices?.join(',') ?? '';
    } else {
      answer = json['answer']?.toString() ?? json['correctAnswer']?.toString() ?? '';
    }

    return QuestionModelHive(
      id: json['id']?.toString() ?? DateTime.now().toString(),
      text: json['text']?.toString() ?? '',
      type: questionType,
      answer: answer,
      options: (json['options'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ??
          [],
      points: json['maxPoints'] as int? ?? 1,
      source: QuestionSource.bank,
    );
  }

  factory QuestionModelHive.fromAIJson(
    Map<String, dynamic> json, {
    int index = 0,
  }) {
    final options = (json['options'] as List<dynamic>?)
        ?.map((o) => o.toString())
        .toList();

    // correctOptions is List<int> from the API — join as "0,1" style
    final correctOptions = (json['correctOptions'] as List<dynamic>?)
        ?.map((e) => e as int)
        .toList();

    final String answerValue;
    if (correctOptions != null && correctOptions.isNotEmpty) {
      answerValue = correctOptions.join(',');
    } else {
      answerValue = json['textAnswer']?.toString() ?? '';
    }

    final typeStr = json['questionType']?.toString().toUpperCase() ?? '';
    final QuestionType questionType;
    if (typeStr == 'MCQ') {
      questionType = QuestionType.mcq;
    } else if (typeStr == 'TRUE_FALSE' || typeStr == 'TRUE_FALSE') {
      questionType = QuestionType.trueFalse;
    } else {
      questionType = QuestionType.shortAnswer;
    }

    return QuestionModelHive(
      id: '${DateTime.now().microsecondsSinceEpoch}_$index',
      text: json['question']?.toString() ?? '',
      type: questionType,
      answer: answerValue,
      options: options ?? [],
      points: json['maxPoints'] as int? ?? 1,
      source: QuestionSource.ai,
    );
  }
}

extension QuestionTypeX on QuestionType {
  String toApiString() {
    switch (this) {
      case QuestionType.mcq:
      case QuestionType.trueFalse:
        return 'MCQ';
      case QuestionType.shortAnswer:
        return 'WRITING';
    }
  }
}
