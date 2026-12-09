import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:moc_mobile/domain/entities/handoff_entity.dart';
import 'package:moc_mobile/domain/use_cases/handoff/handoff_use_case.dart';

part 'moc_video_event.dart';
part 'moc_video_state.dart';

class MocVideoBloc extends Bloc<MocVideoEvent, MocVideoState> {
  MocVideoBloc({required this.handoffUseCase}) : super(const MocVideoState()) {
    on<MocVideoOpened>(_onOpened);
    on<MocVideoSessionExpired>(_onSessionExpired);
  }

  final HandoffUseCase handoffUseCase;

  void _onOpened(
    MocVideoOpened event,
    Emitter<MocVideoState> emit,
  ) {
    final url = event.handoffEntity.handoffUrl?.trim();
    if (url == null || url.isEmpty) {
      emit(
        state.copyWith(
          status: MocVideoStatus.error,
          errorMessage: 'No handoff data',
          clearHandoffUrl: true,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: MocVideoStatus.ready,
        handoffUrl: url,
        clearError: true,
      ),
    );
  }

  Future<void> _onSessionExpired(
    MocVideoSessionExpired event,
    Emitter<MocVideoState> emit,
  ) async {
    if (state.status == MocVideoStatus.refreshing) return;

    emit(
      state.copyWith(
        status: MocVideoStatus.refreshing,
        clearError: true,
      ),
    );

    try {
      final HandoffEntity handoff = await handoffUseCase.call();
      final url = handoff.handoffUrl?.trim();
      if (url == null || url.isEmpty) {
        emit(
          state.copyWith(
            status: MocVideoStatus.error,
            errorMessage: 'Could not refresh library session.',
          ),
        );
        return;
      }

      emit(
        state.copyWith(
          status: MocVideoStatus.ready,
          handoffUrl: url,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: MocVideoStatus.error,
          errorMessage: 'Could not refresh library session. Try again.',
        ),
      );
    }
  }
}
