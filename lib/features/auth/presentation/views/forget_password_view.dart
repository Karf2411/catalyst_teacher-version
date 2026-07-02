import 'package:catalyst/core/widgets/base_scaffold.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_state.dart';
import 'package:catalyst/features/auth/presentation/widgets/auth_background.dart';
import 'package:catalyst/core/widgets/custom_button.dart';
import 'package:catalyst/core/widgets/custom_textformfield.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:catalyst/core/navigation/auth_router.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  AutovalidateMode autoValidate = AutovalidateMode.disabled;

  @override
  void dispose() {
    emailController.dispose();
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
            GoRouter.of(context).push(AuthRouter.sendEmail);
          }
          if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errMessage)));
          }
        },
        child: Stack(
          children: [
            AuthBackground(
              child: Column(
                children: [
                  Spacer(),
                  Form(
                    autovalidateMode: autoValidate,
                    key: _formKey,

                    // ===== email textfield =====
                    child: CustomTextformfield(
                      controller: emailController,
                      label: 'enter your email',
                      icon: CupertinoIcons.mail,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter your email';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 100),

                  // ===== send button =====
                  CustomButton(
                    text: 'SEND',
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        context.read<AuthCubit>().forgotPassword(
                          email: emailController.text,
                        );
                      } else {
                        setState(() {
                          autoValidate = AutovalidateMode.onUserInteraction;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 10),

                  Spacer(),
                ],
              ),
            ),

            // ===== back button =====
            Positioned(
              top: 12,
              child: IconButton(
                onPressed: () => GoRouter.of(context).pop(),
                icon: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    size: 30,
                    Icons.arrow_back,
                    color: Colors.black.withOpacity(0.8),
                  ),
                ),
              ),
            ),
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
