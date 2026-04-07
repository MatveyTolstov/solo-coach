import 'package:equatable/equatable.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Старт приложения, до проверки токена.
final class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Проверка сохранённой сессии.
final class AuthChecking extends AuthState {
  const AuthChecking();
}

/// Отправка логина / регистрации.
final class AuthSigningIn extends AuthState {
  const AuthSigningIn();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthFailureState extends AuthState {
  const AuthFailureState(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
