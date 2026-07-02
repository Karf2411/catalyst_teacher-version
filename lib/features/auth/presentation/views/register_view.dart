import 'package:catalyst/core/keys/app_colors.dart';
import 'package:catalyst/core/keys/assets.dart';
import 'package:catalyst/core/navigation/auth_router.dart';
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
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  AutovalidateMode autoValidate = AutovalidateMode.disabled;
  final TextEditingController nameController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    userNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BaseScaffold(
      child: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            GoRouter.of(
              context,
            ).go(AuthRouter.login, extra: emailController.text);
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errMessage)));
          }
        },
        child: Stack(
          children: [
            AuthBackground(
              child: Form(
                key: _formKey,
                autovalidateMode: autoValidate,
                child: Column(
                  children: [
                    SvgPicture.asset(Assets.catalyst, fit: BoxFit.cover),
                    const SizedBox(height: 60),

                    // ============= textfields ===========
                    CustomTextformfield(
                      controller: nameController,
                      label: 'Full name',
                      icon: CupertinoIcons.person,
                      validator: Validation.validateName,
                    ),
                    const SizedBox(height: 20),
                    CustomTextformfield(
                      controller: userNameController,
                      label: 'Username',
                      icon: CupertinoIcons.lock,
                      validator: Validation.validatePassword,
                    ),
                    const SizedBox(height: 20),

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
                    const SizedBox(height: 20),

                    CustomTextformfield(
                      controller: confirmPasswordController,
                      label: 'Confirm Password',
                      icon: CupertinoIcons.lock,
                      isPassword: true,
                      validator: (value) => Validation.validateConfirmPassword(
                        value,
                        passwordController.text,
                      ),
                    ),

                    const SizedBox(height: 50),

                    /// Sign Up button
                    CustomButton(
                      text: 'SIGN UP',
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          context.read<AuthCubit>().signUp(
                            email: emailController.text,
                            password: passwordController.text,
                            userName: userNameController.text,
                            fullName: nameController.text,
                          );
                        } else {
                          setState(() {
                            autoValidate = AutovalidateMode.always;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    /// Already have account
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const CustomText(
                          text: 'Already have an account?',
                          color: AppColors.text,
                        ),
                        const SizedBox(width: 5),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.color2,
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () {
                            GoRouter.of(context).go(AuthRouter.login);
                          },
                          child: CustomText(
                            text: 'LOGIN',
                            color: AppColors.color2,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ===== loading =====
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, state) {
                if (state is AuthLoading) {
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
