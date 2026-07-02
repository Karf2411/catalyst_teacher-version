import 'package:catalyst/core/app/app_scope.dart';
import 'package:catalyst/core/app/user_scope.dart';
import 'package:catalyst/core/navigation/factory_router.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:catalyst/features/auth/presentation/cubit/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, state) {
        if (state is AuthUnknown) {
          return const MaterialApp(
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        final router = state is AuthAuthenticated
            ? RouterFactory.createAppRouter()
            : RouterFactory.createAuthRouter();

        Widget app = MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
        );

        app = AppScope(child: app);

        if (state is AuthAuthenticated) {
          app = UserScope(child: app);
        }

        return app;
      },
    );
  }
}
