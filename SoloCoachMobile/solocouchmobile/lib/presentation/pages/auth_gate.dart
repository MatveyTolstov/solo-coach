import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/auth_bloc.dart';
import '../bloc/auth/auth_state.dart';
import 'home_shell_page.dart';
import 'login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        switch (state) {
          case AuthInitial _:
          case AuthChecking _:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          case AuthAuthenticated _:
            return const HomeShellPage();
          case AuthUnauthenticated _:
          case AuthSigningIn _:
          case AuthFailureState _:
            return const LoginPage();
        }
      },
    );
  }
}
