import 'package:catalyst/features/auth/presentation/views/email_verification_view.dart';
import 'package:catalyst/features/auth/presentation/views/forget_password_view.dart';
import 'package:catalyst/features/auth/presentation/views/login_view.dart';
import 'package:catalyst/features/auth/presentation/views/register_view.dart';
import 'package:go_router/go_router.dart';

class AuthRouter {
  static const String login = '/login';
  static const String register = '/register';
  static const String forgetPassword = '/forgetPassword';
  static const String sendEmail = '/sendEmail';
  static const String emailVerification = '/emailVerification';
  static const String emailVerified = '/emailVerified';

  static final List<RouteBase> routes = [
    GoRoute(path: login, builder: (context, state) => const LoginView()),
    GoRoute(path: register, builder: (context, state) => const RegisterView()),
    GoRoute(
      path: forgetPassword,
      builder: (context, state) => const ForgetPassword(),
    ),
    GoRoute(
      path: emailVerification,
      builder: (context, state) =>
          EmailVerificationView(email: state.extra as String),
    ),
  ];
}
