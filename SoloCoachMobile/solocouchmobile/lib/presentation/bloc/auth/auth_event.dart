import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

final class AuthLoginSubmitted extends AuthEvent {
  const AuthLoginSubmitted({required this.login, required this.password});

  final String login;
  final String password;

  @override
  List<Object?> get props => [login, password];
}

final class AuthRegisterSubmitted extends AuthEvent {
  const AuthRegisterSubmitted({
    required this.name,
    required this.login,
    required this.password,
    required this.email,
  });

  final String name;
  final String login;
  final String password;
  final String email;

  @override
  List<Object?> get props => [name, login, password, email];
}

final class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}
