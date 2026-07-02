import 'package:catalyst/core/di/app_scope.dart';
import 'package:catalyst/features/my%20classes/presentation/views/class_exams_view.dart';
import 'package:catalyst/features/my%20classes/presentation/views/exam_students_view.dart';
import 'package:catalyst/features/my%20classes/presentation/views/student_review_view.dart';
import 'package:catalyst/features/exam/presentation/views/create_exam_view.dart';
import 'package:catalyst/features/exam/presentation/views/exam_questions_view.dart';
import 'package:catalyst/features/home/presentation/views/home_view.dart';
import 'package:catalyst/core/navigation/roots.dart';
import 'package:catalyst/features/student%20requests/data/repos/student_requests_repo_impl.dart';
import 'package:catalyst/features/student%20requests/presentation/cubits/get%20students%20requests%20cubit/get_students_requests_cubit.dart';
import 'package:catalyst/features/student%20requests/presentation/views/student_profile.dart';
import 'package:catalyst/features/student%20requests/presentation/views/student_requests.dart';
import 'package:catalyst/features/my%20classes/presentation/views/my_classes_view.dart';
import 'package:catalyst/features/question_bank/presentation/views/my_question_bank_view.dart';
import 'package:catalyst/features/auto%20grade/presentation/views/auto_grade_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class UserRouter {
  static const String root = '/root';
  static const String home = '/home';
  static const String createExam = '/createExam';
  static const String questionBank = '/questionBank';
  static const String autoGrade = '/autoGrade';
  static const String studentRequests = '/studentRequests';
  static const String studentProfile = '/studentProfile';
  static const String myClasses = '/myClasses';
  static const String studentsInClass = '/studentsInClass';
  static const String examQuestions = '/examQuestions';
  static const String examStudents = '/examStudents';
  static const String studentReview = '/studentReview';
  static const String classExams = '/classExams';
  static const String myQuestionBank = '/myQuestionBank';

  static final List<RouteBase> routes = [
    GoRoute(path: root, builder: (context, state) => const Root()),
    GoRoute(path: home, builder: (context, state) => const HomeView()),
    GoRoute(
      path: createExam,
      builder: (context, state) => const CreateExamPage(),
    ),
    GoRoute(
      path: examQuestions,
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final defaultPoints = extra?['defaultPoints'] as int?;
        final classId = extra?['classId'] as String?;

        return ExamQuestionsPage(
          defaultPoints: defaultPoints,
          classId: classId,
        );
      },
    ),
    GoRoute(
      path: autoGrade,
      builder: (context, state) => const AutoGradeView(),
    ),
    GoRoute(
      path: studentRequests,
      builder: (context, state) => BlocProvider(
        create: (context) =>
            GetStudentsRequestsCubit(sl.get<StudentRequestsRepoImpl>()),
        child: const StudentRequestsView(),
      ),
    ),
    GoRoute(
      path: studentProfile,
      builder: (context, state) => StudentProfile(from: state.extra as String),
    ),
    GoRoute(
      path: myClasses,
      builder: (context, state) => const MyClassesView(),
    ),
    GoRoute(
      path: classExams,
      builder: (context, state) => ClassExamsView(lessonId: state.extra as int),
    ),
    GoRoute(
      path: examStudents,
      builder: (context, state) => ExamStudentsView(examId: state.extra as int),
    ),
    GoRoute(
      path: studentReview,
      builder: (context, state) =>
          StudentReviewView(studentExamId: state.extra as int),
    ),
    GoRoute(
      path: myQuestionBank,
      builder: (context, state) {
        final lessonId = state.extra as String? ?? '';
        return MyQuestionBankView(lessonId: lessonId);
      },
    ),
  ];
}
