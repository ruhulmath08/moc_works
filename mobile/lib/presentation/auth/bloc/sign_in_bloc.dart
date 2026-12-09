import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moc_mobile/core/error/exceptions.dart';
import 'package:moc_mobile/data/data_source/app_preferences.dart';
import 'package:moc_mobile/domain/entities/auth_session_entity.dart';
import 'package:moc_mobile/domain/use_cases/session/save_session_use_case.dart';
import 'package:moc_mobile/domain/use_cases/sign_in/sign_in_use_case.dart';

part 'sign_in_event.dart';
part 'sign_in_state.dart';

class SignInBloc extends Bloc<SignInEvent, SignInState> {
  SignInBloc({
    required this.loginUseCase,
    required this.saveSessionUseCase,
    required this.appPreferences,
  }) : super(SignInState(email: appPreferences.readEmail() ?? '')) {
    on<SignInUsernameChange>(_onSignInUsernameChange);
    on<SignInPasswordChange>(_onSignInPasswordChange);
    on<SignInSubmitted>(_onSignInSubmitted);
  }

  final SignInUseCase loginUseCase;
  final SaveSessionUseCase saveSessionUseCase;
  final AppPreferences appPreferences;

  void _onSignInUsernameChange(
    SignInUsernameChange event,
    Emitter<SignInState> emit,
  ) {
    emit(state.copyWith(email: event.email));
  }

  void _onSignInPasswordChange(
    SignInPasswordChange event,
    Emitter<SignInState> emit,
  ) {
    emit(state.copyWith(password: event.password));
  }

  Future<void> _onSignInSubmitted(
    SignInSubmitted event,
    Emitter<SignInState> emit,
  ) async {
    emit(
      state.copyWith(
        signInStateEnum: SignInStateEnum.loading,
        clearMessage: true,
      ),
    );

    try {
      final session = await loginUseCase(
        email: state.email,
        password: state.password,
      );
      await saveSessionUseCase(session: session);
      await appPreferences.saveEmail(session.user.email);
      emit(
        state.copyWith(
          signInStateEnum: SignInStateEnum.success,
          session: session,
          clearMessage: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          signInStateEnum: SignInStateEnum.fail,
          message: _mapError(error),
          clearSession: true,
        ),
      );
    }
  }

  String _mapError(Object error) {
    if (error is AuthException) return error.message;
    if (error is NetworkException) return error.message;
    if (error is ServerException) return error.message;
    if (error is CacheException) return error.message;
    return 'Something went wrong. Please try again.';
  }
}
