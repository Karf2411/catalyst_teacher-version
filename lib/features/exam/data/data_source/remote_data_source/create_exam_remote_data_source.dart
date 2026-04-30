import 'package:catalyst/core/databases/api/constant.dart';
import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:catalyst/features/exam/data/models/create_exam_request_model.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';

abstract class CreateExamRemoteDataSource {
  Future<String> createExam(
    String lessonId,
    ExamInfo examInfo,
    List<QuestionModelHive> questions,
  );
}

class CreateExamRemoteDataSourceImpl implements CreateExamRemoteDataSource {
  final DioService dioService;
  CreateExamRemoteDataSourceImpl({required this.dioService});
  @override
  Future<String> createExam(
    String lessonId,
    ExamInfo examInfo,
    List<QuestionModelHive> questions,
  ) async {
    final requestModel = CreateExamRequestModel.fromDomain(examInfo, questions);
    final response = await dioService.post(
      path: EndPoint.createExam.replaceAll('{id}', lessonId),
      data: requestModel.toJson(),
    );
    return (response['message'] ?? 'Exam created successfully');
  }
}
