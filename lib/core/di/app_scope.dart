import 'package:catalyst/core/databases/api/api_interceptors.dart';
import 'package:catalyst/core/services/device_registeration_service.dart';
import 'package:catalyst/core/services/session_manager.dart';
import 'package:catalyst/core/services/session_service.dart';
import 'package:catalyst/core/services/refresh_token_service.dart';
import 'package:catalyst/core/utils/secure_storage_service.dart';
import 'package:catalyst/features/auth/domain/repos/auth_repo.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:dio/dio.dart';
import 'package:catalyst/core/databases/api/dio_service.dart';
import 'package:catalyst/features/auth/data/data_source/remote_data_source.dart';
import 'package:catalyst/features/auth/data/repos/auth_repo_implementation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

final sl = GetIt.instance;
void setupAppScope() {
  sl.registerLazySingleton<Dio>(() => Dio());

  sl.registerLazySingleton<Dio>(instanceName: 'refresh_dio', () => Dio());

  sl.registerLazySingleton<DioService>(
    () => DioService(dio: sl<Dio>(), apiInterceptors: sl<ApiInterceptors>()),
  );

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageServiceImpl(storage: sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<SessionService>(
    () => SessionService(secureStorage: sl<SecureStorageService>()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImplementation(apiService: sl<DioService>()),
  );
  sl.registerLazySingleton<AuthRepo>(
    () => AuthRepoImplementation(
      authRemoteDataSource: sl<AuthRemoteDataSource>(),
    ),
  );

  sl.registerLazySingleton<DeviceRegistrationService>(
    () => DeviceRegistrationService(),
  );

  sl.registerLazySingleton<TokenRefreshService>(
    () => TokenRefreshService(
      dio: sl<Dio>(instanceName: 'refresh_dio'),
      sessionService: sl<SessionService>(),
    ),
  );

  sl.registerLazySingleton<SessionManager>(
    () => SessionManager(sessionService: sl<SessionService>()),
  );

  sl.registerLazySingleton<ApiInterceptors>(
    () => ApiInterceptors(
      dio: sl<Dio>(),
      sessionService: sl<SessionService>(),
      sessionManager: sl<SessionManager>(),
      tokenRefreshService: sl<TokenRefreshService>(),
    ),
  );

  sl.registerLazySingleton<AuthCubit>(
    () => AuthCubit(
      sl<AuthRepo>(),
      sl<SessionManager>(),
      sl<DeviceRegistrationService>(),
    ),
  );
}
