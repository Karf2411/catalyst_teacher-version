import 'package:hive/hive.dart';
part 'exam_info_model.g.dart';

@HiveType(typeId: 0)
class ExamInfo {
  @HiveField(0)
  final String? title;
  @HiveField(1)
  final String? description;
  @HiveField(2)
  final int? totalMarks;
  @HiveField(3)
  final int? durationMinutes;
  @HiveField(4)
  final DateTime? scheduledAt;

  @HiveField(5)
  final List<String> classIds;

  @HiveField(6)
  final int? defaultPoints;

  @HiveField(7)
  final String? examType;

  @HiveField(8)
  final DateTime? closingDate;

  ExamInfo({
    this.title,
    this.description,
    this.totalMarks,
    this.durationMinutes,
    this.scheduledAt,
    this.classIds = const [],
    this.defaultPoints,
    this.examType,
    this.closingDate,
  });
}
