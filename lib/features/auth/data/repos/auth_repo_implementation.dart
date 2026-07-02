import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/auth/data/data_source/remote_data_source.dart';
import 'package:catalyst/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:catalyst/features/auth/data/models/update_password_model.dart';
import 'package:catalyst/features/auth/domain/entities/auth_session_entity.dart';
import 'package:catalyst/features/auth/domain/repos/auth_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

class AuthRepoImplementation implements AuthRepo {
  final AuthRemoteDataSource authRemoteDataSource;
  AuthRepoImplementation({required this.authRemoteDataSource});

  // =================== login ===================
  @override
  Future<Either<Failure, AuthSessionEntity>> login(
    Map<String, dynamic> loginData,
  ) async {
    try {
      final model = await authRemoteDataSource.login(loginData);

      final entity = model.toEntity();
      return Right(entity);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  // =================== signUp ===================
  @override
  Future<Either<Failure, String>> signUp(
    Map<String, dynamic> signUpData,
  ) async {
    try {
      final model = await authRemoteDataSource.signUp(signUpData);
      return Right(model.message);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(ServerFailure(e.toString()));
    }
  }

  // =================== forgotPassword => (send email with reset link) ===================
  @override
  Future<Either<Failure, UpdatePasswordResponseModel>> forgotPassword(
    Map<String, dynamic> forgotPasswordData,
  ) async {
    try {
      final response = await authRemoteDataSource.forgotPassword(
        forgotPasswordData,
      );
      return right(response);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }

  // =================== resendVerificationEmail ===================
  @override
  Future<Either<Failure, UpdatePasswordResponseModel>> resendVerificationEmail(
    Map<String, dynamic> resendData,
  ) async {
    try {
      final response = await authRemoteDataSource.resendVerificationEmail(
        resendData,
      );
      return right(response);
    } catch (e) {
      if (e is DioException) {
        return left(ServerFailure.fromDioError(e));
      }
      return left(ServerFailure(e.toString()));
    }
  }
}
