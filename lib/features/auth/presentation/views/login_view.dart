import 'package:catalyst/core/keys/app_colors.dart';
import 'package:catalyst/core/keys/assets.dart';
import 'package:catalyst/core/navigation/auth_router.dart';
import 'package:catalyst/core/navigation/user_router.dart';
import 'package:catalyst/core/utils/vlidation.dart';
import 'package:catalyst/core/widgets/base_scaffold.dart';
import 'package:catalyst/core/widgets/custom_text.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_state.dart';
import 'package:catalyst/features/auth/presentation/widgets/auth_background.dart';
import 'package:catalyst/core/widgets/custom_button.dart';
import 'package:catalyst/core/widgets/custom_textformfield.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode autoValidateMode = AutovalidateMode.disabled;
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errMessage)));
          }
          if (state is AuthAuthenticated) {
            GoRouter.of(context).go(UserRouter.root);
          }
          if (state is AuthEmailVerificationRequired) {
            GoRouter.of(
              context,
            ).push(AuthRouter.emailVerification, extra: state.email);
          }
        },
        child: Stack(
          children: [
            AuthBackground(
              child: Form(
                key: _formKey,
                autovalidateMode: autoValidateMode,
                child: Column(
                  // ===== textfields =====
                  children: [
                    const SizedBox(height: 10),
                    SvgPicture.asset(Assets.catalyst, fit: BoxFit.cover),
                    const SizedBox(height: 60),
                    CustomTextformfield(
                      controller: emailController,
                      label: 'Email',
                      icon: CupertinoIcons.mail,
                      validator: Validation.validateEmail,
                    ),
                    const SizedBox(height: 20),
                    CustomTextformfield(
                      controller: passwordController,
                      label: 'Password',
                      icon: CupertinoIcons.lock,
                      validator: Validation.validatePassword,
                      isPassword: true,
                    ),

                    // ===== forget password =====
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          GoRouter.of(context).push(AuthRouter.forgetPassword);
                        },
                        child: CustomText(
                          text: 'Forgot Password?',
                          color: AppColors.color2,
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 55),

                    // ===== login button =====
                    CustomButton(
                      text: 'LOGIN',
                      onPressed: () {
                        autoValidateMode = AutovalidateMode.always;
                        setState(() {});
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().login(
                            emailController.text,
                            passwordController.text,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 15),

                    // ===== don't have an account =====
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CustomText(
                          text: 'Don\'t have an account?',
                          color: AppColors.text,
                          fontSize: 14,
                        ),
                        const SizedBox(width: 5),
                        TextButton(
                          onPressed: () {
                            GoRouter.of(context).push(AuthRouter.register);
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.color2,
                            padding: EdgeInsets.zero,
                          ),
                          child: const CustomText(
                            text: 'SIGN UP',
                            color: AppColors.color2,
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading && state.action == AuthAction.login) {
                  return Container(
                    color: Colors.black.withValues(alpha: 0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }
}
