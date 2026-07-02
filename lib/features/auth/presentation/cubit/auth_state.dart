enum AuthAction {
  login,
  register,
  logout,
  forgotPassword,
  resendVerification,
  checkAuth,
}

abstract class AuthState {
  const AuthState();
}

/// أول ما التطبيق يفتح
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

/// تحميل لأي عملية Auth
class AuthLoading extends AuthState {
  final AuthAction action;

  const AuthLoading(this.action);
}

/// المستخدم مسجل دخول
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated();
}

/// المستخدم مطلوب منه تفعيل الايميل
class AuthEmailVerificationRequired extends AuthState {
  final String email;

  const AuthEmailVerificationRequired(this.email);
}

/// المستخدم مش مسجل دخول
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// نجاح عملية لا ينتج عنها Session
/// زي Register أو Forgot Password
class AuthSuccess extends AuthState {
  final AuthAction action;
  final String message;

  const AuthSuccess(this.action, this.message);
}

/// فشل أي عملية
class AuthFailure extends AuthState {
  final String errMessage;

  const AuthFailure(this.errMessage);
}
