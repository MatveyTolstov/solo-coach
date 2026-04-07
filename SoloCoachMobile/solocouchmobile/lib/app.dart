import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'injection_container.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/auth/auth_event.dart';
import 'presentation/pages/auth_gate.dart';

class SoloCoachApp extends StatefulWidget {
  const SoloCoachApp({super.key});

  @override
  State<SoloCoachApp> createState() => _SoloCoachAppState();
}

class _SoloCoachAppState extends State<SoloCoachApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // If token was cleared/expired while the app was backgrounded.
      sl<AuthBloc>().add(const AuthCheckRequested());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(const AuthCheckRequested()),
      child: MaterialApp(
        title: 'SoloCoach',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF006A6A),
          useMaterial3: true,
        ),
        home: const AuthGate(),
      ),
    );
  }
}
