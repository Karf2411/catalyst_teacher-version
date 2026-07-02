import 'package:catalyst/core/errors/exceptions.dart';
import 'package:catalyst/features/auth/data/models/update_password_model.dart';
import 'package:catalyst/features/auth/domain/entities/auth_session_entity.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepo {
  Future<Either<Failure, AuthSessionEntity>> login(
    Map<String, dynamic> loginData,
  );
  Future<Either<Failure, String>> signUp(Map<String, dynamic> signUpData);
  Future<Either<Failure, UpdatePasswordResponseModel>> forgotPassword(
    Map<String, dynamic> forgotPasswordData,
  );
  Future<Either<Failure, UpdatePasswordResponseModel>> resendVerificationEmail(
    Map<String, dynamic> resendData,
  );
}
