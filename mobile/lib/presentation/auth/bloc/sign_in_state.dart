part of 'sign_in_bloc.dart';

enum SignInStateEnum { initial, loading, success, fail }

final class SignInState extends Equatable {
  const SignInState({
    this.signInStateEnum = SignInStateEnum.initial,
    this.email = '',
    this.password = '',
    this.message,
    this.session,
  });

  final SignInStateEnum signInStateEnum;
  final String email;
  final String password;
  final String? message;
  final AuthSessionEntity? session;

  SignInState copyWith({
    SignInStateEnum? signInStateEnum,
    String? email,
    String? password,
    String? message,
    AuthSessionEntity? session,
    bool clearMessage = false,
    bool clearSession = false,
  }) {
    return SignInState(
      signInStateEnum: signInStateEnum ?? this.signInStateEnum,
      email: email ?? this.email,
      password: password ?? this.password,
      message: clearMessage ? null : (message ?? this.message),
      session: clearSession ? null : (session ?? this.session),
    );
  }

  @override
  List<Object?> get props => [
    signInStateEnum,
    email,
    password,
    message,
    session,
  ];
}
