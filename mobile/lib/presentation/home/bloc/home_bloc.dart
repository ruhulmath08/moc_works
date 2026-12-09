import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moc_mobile/domain/entities/handoff_entity.dart';
import 'package:moc_mobile/domain/use_cases/handoff/handoff_use_case.dart';

part 'home_event.dart';

part 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc({required this.handoffUseCase}) : super(HomeState()) {
    on<GoToMocVideoEvent>(_onGoToMocVideoEvent);
  }

  final HandoffUseCase handoffUseCase;

  FutureOr<void> _onGoToMocVideoEvent(
    GoToMocVideoEvent event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(signInState: HomeStateEnum.loading));

    try {
      final HandoffEntity handoff = await handoffUseCase.call();
      emit(
        state.copyWith(
          signInState: HomeStateEnum.success,
          handoffEntity: handoff,
        ),
      );
    } catch (e) {
      emit(state.copyWith(signInState: HomeStateEnum.fail));
    }
  }
}
