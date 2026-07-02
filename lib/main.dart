import 'dart:io';
import 'package:catalyst/core/app/auth_gate.dart';
import 'package:catalyst/core/di/app_scope.dart';
import 'package:catalyst/core/keys/cache_constant.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:catalyst/features/exam/data/models/exam_info_model.dart';
import 'package:catalyst/features/exam/data/models/question_model.dart';
import 'package:flutter/material.dart';
import 'package:catalyst/core/databases/cache/cache_helper.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:catalyst/firebase_options.dart';
import 'package:catalyst/core/services/notification_service.dart';

void main() async {
  // ensure flutter binding
  WidgetsFlutterBinding.ensureInitialized();

  // init hive
  await Hive.initFlutter();

  // register adapters
  Hive.registerAdapter(ExamInfoAdapter());
  Hive.registerAdapter(QuestionTypeAdapter());
  Hive.registerAdapter(QuestionAdapter());
  Hive.registerAdapter(QuestionSourceAdapter());

  // open boxes
  await Hive.openBox<ExamInfo>(Constant.examInfoKey);
  await Hive.openBox<QuestionModelHive>(Constant.questionsKey);

  // load env
  await dotenv.load(fileName: ".env");

  // init cache
  CacheHelper.init();

  setupAppScope();

  // init firebase
  if (!Platform.isLinux) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  // init notification service
  if (!Platform.isLinux) {
    await NotificationService.init();
  }

  // run app
  runApp(
    BlocProvider(
      create: (_) => sl<AuthCubit>()..checkAuth(),
      child: const AuthGate(),
    ),
  );
}
