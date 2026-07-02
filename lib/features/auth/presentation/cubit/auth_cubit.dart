import 'dart:async';
import 'package:catalyst/core/services/device_registeration_service.dart';
import 'package:catalyst/core/services/session_manager.dart';
import 'package:catalyst/features/auth/data/models/auth_request_model.dart';
import 'package:catalyst/features/auth/data/models/forget_password_request.dart';
import 'package:catalyst/features/auth/domain/entities/auth_session_entity.dart';
import 'package:catalyst/features/auth/domain/repos/auth_repo.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:catalyst/core/errors/exceptions.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._authRepo,
    this._sessionManager,
    this._deviceRegistrationService,
  ) : super(const AuthUnknown()) {
    _sessionSubscription = _sessionManager.onSessionEnded.listen((_) {
      if (!isClosed && state is! AuthUnauthenticated) {
        emit(const AuthUnauthenticated());
      }
    });
  }
  final AuthRepo _authRepo;
  final SessionManager _sessionManager;
  final DeviceRegistrationService _deviceRegistrationService;
  late final StreamSubscription<void> _sessionSubscription;

  // ========================= check auth =========================
  Future<void> checkAuth() async {
    final isAuthenticated = await _sessionManager.isAuthenticated();

    if (isAuthenticated) {
      await _sessionManager.restore();
      emit(AuthAuthenticated());
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  // ========================= login =========================
  Future<void> login(String email, String password) async {
    emit(AuthLoading(AuthAction.login));

    final deviceData = await _deviceRegistrationService.getDeviceData();

    Either<Failure, AuthSessionEntity> result = await _authRepo.login(
      LoginRequest(
        email: email,
        password: password,
        deviceData: deviceData,
      ).toJson(),
    );

    await result.fold(
      (failure) async {
        if (!isClosed) {
          emit(AuthFailure(failure.errMessage));
        }
      },
      (sessionEntity) async {
        if (!sessionEntity.isConfirmed) {
          emit(AuthEmailVerificationRequired(sessionEntity.email));

          return;
        }

        await _sessionManager.start(session: sessionEntity);
        emit(const AuthAuthenticated());
      },
    );
  }

  // ========================= sign up =========================
  Future<void> signUp({
    required String fullName,
    required String userName,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading(AuthAction.register));

    final deviceData = await _deviceRegistrationService.getDeviceData();

    Either<Failure, String> result = await _authRepo.signUp(
      SignUpRequest(
        fullName: fullName,
        userName: userName,
        email: email,
        password: password,
        deviceData: deviceData,
      ).toJson(),
    );

    await result.fold(
      (failure) async {
        if (!isClosed) {
          emit(AuthFailure(failure.errMessage));
        }
      },
      (message) async {
        if (!isClosed) {
          emit(AuthSuccess(AuthAction.register, message));
        }
      },
    );
  }

  //================================= logout =================================
  Future<void> logout() async {
    emit(AuthLoading(AuthAction.logout));

    await _sessionManager.end();
    emit(const AuthUnauthenticated());
  }

  //============================ resend verification email ============================
  Future<void> resendVerificationEmail(String email) async {
    emit(AuthLoading(AuthAction.resendVerification));
    final result = await _authRepo.resendVerificationEmail({'email': email});
    await result.fold(
      (failure) async {
        if (!isClosed) {
          emit(AuthFailure(failure.errMessage));
        }
      },
      (model) async {
        if (!isClosed) {
          emit(AuthSuccess(AuthAction.resendVerification, model.message));
        }
      },
    );
  }

  // =================== forgotPasswordPage (enter email) ===================
  Future<void> forgotPassword({required String email}) async {
    emit(AuthLoading(AuthAction.forgotPassword));
    final result = await _authRepo.forgotPassword(
      ForgotPasswordRequest(email: email).toJson(),
    );
    await result.fold(
      (failure) async {
        if (!isClosed) {
          emit(AuthFailure(failure.errMessage));
        }
      },
      (message) async {
        if (!isClosed) {
          emit(AuthSuccess(AuthAction.forgotPassword, message.message));
        }
      },
    );
  }

  @override
  Future<void> close() {
    _sessionSubscription.cancel();
    return super.close();
  }
}
