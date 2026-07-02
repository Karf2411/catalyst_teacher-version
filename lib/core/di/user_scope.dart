import 'package:catalyst/features/my%20classes/presentation/cubits/create%20class%20cubit/create_class_cubit.dart';
import 'package:catalyst/features/my%20classes/presentation/cubits/get%20my%20classes%20cubit/get_my_classes_cubit_cubit.dart';
import 'package:catalyst/features/student%20requests/data/repos/student_requsets_repo.dart';
import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:catalyst/features/ai/data/data_sources/ai_remote_data_source.dart';
import 'package:catalyst/features/ai/data/repos/ai_repo_impl.dart';
import 'package:catalyst/features/ai/presentation/cubit/ai_cubit.dart';
import 'package:catalyst/features/exam/data/data_source/remote_data_source/create_exam_remote_data_source.dart';
import 'package:catalyst/features/my%20classes/data/data_source/remote_data_source.dart';
import 'package:catalyst/features/my%20classes/data/data_sources/exam_details_remote_data_source.dart';
import 'package:catalyst/features/my%20classes/data/data_sources/student_review_remote_data_source.dart';
import 'package:catalyst/features/my%20classes/data/repos/exam_details_repo_impl.dart';
import 'package:catalyst/features/my%20classes/data/repos/student_review_repo_impl.dart';
import 'package:catalyst/features/my%20classes/presentation/cubits/exam_details_cubit/exam_details_cubit.dart';
import 'package:catalyst/features/my%20classes/presentation/cubits/student_review_cubit/student_review_cubit.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_info_cubit/create_exam_info_cubit.dart';
import 'package:catalyst/features/exam/presentation/cubits/create_exam_questions_cubit/create_exam_questions_cubit.dart';
import 'package:catalyst/features/exam/data/data_source/local_data_source/create_exam_local_data_source.dart';
import 'package:catalyst/features/exam/data/repos/create_exam_repo_impl.dart';

// ===== my classes =====
import 'package:catalyst/features/my classes/data/repos/my_classes_repo_impl.dart';

// ===== student requests =====
import 'package:catalyst/features/student requests/data/repos/student_requests_repo_impl.dart';
import 'package:catalyst/features/student requests/presentation/cubits/approve reject request/approve_reject_request_cubit.dart';

// ===== question bank =====
import 'package:catalyst/features/question_bank/data/data_sources/question_bank_remote_data_source.dart';
import 'package:catalyst/features/question_bank/data/repos/question_bank_repo_impl.dart';
import 'package:catalyst/features/question_bank/domain/repo/question_bank_repo.dart';
import 'package:catalyst/features/question_bank/presentation/cubit/question_bank_cubit.dart';

// ===== teacher exam review =====
import 'package:catalyst/features/my classes/data/data_sources/teacher_exam_remote_data_source.dart';
import 'package:catalyst/features/my classes/data/repos/teacher_exam_repo_impl.dart';
import 'package:catalyst/features/my classes/presentation/cubits/teacher_exams_cubit/teacher_exams_cubit.dart';
import 'package:catalyst/features/student%20requests/presentation/cubits/get%20students%20requests%20cubit/get_students_requests_cubit.dart';
import 'package:get_it/get_it.dart';

void registerUserDependencies(GetIt sl) {
  // ========== MY CLASSES ==========
  sl.registerLazySingleton<MyClassesRemoteDataSource>(
    () => MyClassesRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  sl.registerLazySingleton<MyClassesRepoImpl>(
    () => MyClassesRepoImpl(
      dioService: sl<DioService>(),
      remoteDataSource: sl<MyClassesRemoteDataSource>(),
    ),
  );

  // ========== STUDENT REQUESTS ==========
  sl.registerLazySingleton<StudentRequestsRepo>(
    () => StudentRequestsRepoImpl(dioService: sl<DioService>()),
  );

  sl.registerFactory<ApproveRejectRequestCubit>(
    () => ApproveRejectRequestCubit(sl<StudentRequestsRepo>()),
  );

  // ========== CREATE EXAM ==========
  sl.registerLazySingleton<CreateExamLocalDataSource>(
    () => CreateExamLocalDataSourceImpl(),
  );

  sl.registerLazySingleton<CreateExamRemoteDataSource>(
    () => CreateExamRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  // ========== AI FEATURE ==========
  sl.registerLazySingleton<AiRemoteDataSource>(
    () => AiRemoteDataSourceImpl(sl<DioService>()),
  );

  sl.registerLazySingleton<AiRepoImpl>(
    () => AiRepoImpl(sl<AiRemoteDataSource>()),
  );

  sl.registerFactory<AiCubit>(() => AiCubit(sl<AiRepoImpl>()));

  // ========== QUESTION BANK ==========
  sl.registerLazySingleton<QuestionBankRemoteDataSource>(
    () => QuestionBankRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  sl.registerLazySingleton<QuestionBankRepo>(
    () => QuestionBankRepoImpl(
      remoteDataSource: sl<QuestionBankRemoteDataSource>(),
    ),
  );

  sl.registerFactory<QuestionBankCubit>(
    () => QuestionBankCubit(sl<QuestionBankRepo>()),
  );

  // Repo (اللي الكيوبيد بيستخدمه)
  sl.registerLazySingleton<CreateExamRepoImpl>(
    () => CreateExamRepoImpl(
      sl.get<CreateExamLocalDataSource>(),
      sl.get<DioService>(),
      sl.get<CreateExamRemoteDataSource>(),
    ),
  );

  // Cubits
  sl.registerFactory<CreateExamInfoCubit>(
    () => CreateExamInfoCubit(sl<CreateExamRepoImpl>()),
  );
  sl.registerFactory<CreateExamQuestionsCubit>(
    () => CreateExamQuestionsCubit(sl<CreateExamRepoImpl>()),
  );

  // ========== TEACHER EXAM REVIEW ==========
  sl.registerLazySingleton<TeacherExamRemoteDataSource>(
    () => TeacherExamRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  sl.registerLazySingleton<TeacherExamRepoImpl>(
    () => TeacherExamRepoImpl(
      remoteDataSource: sl<TeacherExamRemoteDataSource>(),
    ),
  );

  sl.registerFactory<TeacherExamsCubit>(
    () => TeacherExamsCubit(sl<TeacherExamRepoImpl>()),
  );

  // ========== EXAM DETAILS ==========
  sl.registerLazySingleton<ExamDetailsRemoteDataSource>(
    () => ExamDetailsRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  sl.registerLazySingleton<ExamDetailsRepoImpl>(
    () => ExamDetailsRepoImpl(
      remoteDataSource: sl<ExamDetailsRemoteDataSource>(),
    ),
  );

  sl.registerFactory<ExamDetailsCubit>(
    () => ExamDetailsCubit(sl<ExamDetailsRepoImpl>()),
  );

  // ========== STUDENT REVIEW ==========
  sl.registerLazySingleton<StudentReviewRemoteDataSource>(
    () => StudentReviewRemoteDataSourceImpl(dioService: sl<DioService>()),
  );

  sl.registerLazySingleton<StudentReviewRepoImpl>(
    () => StudentReviewRepoImpl(
      remoteDataSource: sl<StudentReviewRemoteDataSource>(),
    ),
  );

  sl.registerFactory<StudentReviewCubit>(
    () => StudentReviewCubit(sl<StudentReviewRepoImpl>()),
  );

  sl.registerLazySingleton<CreateClassCubit>(
    () => CreateClassCubit(sl<MyClassesRepoImpl>()),
  );

  sl.registerLazySingleton<GetMyClassesCubitCubit>(
    () => GetMyClassesCubitCubit(sl<MyClassesRepoImpl>()),
  );

  sl.registerFactory<GetStudentsRequestsCubit>(
    () => GetStudentsRequestsCubit(sl<StudentRequestsRepo>()),
  );
}
