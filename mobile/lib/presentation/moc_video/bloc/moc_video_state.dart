part of 'moc_video_bloc.dart';

enum MocVideoStatus { initial, ready, refreshing, error }

class MocVideoState {
  const MocVideoState({
    this.status = MocVideoStatus.initial,
    this.handoffUrl,
    this.errorMessage,
  });

  final MocVideoStatus status;
  final String? handoffUrl;
  final String? errorMessage;

  MocVideoState copyWith({
    MocVideoStatus? status,
    String? handoffUrl,
    String? errorMessage,
    bool clearHandoffUrl = false,
    bool clearError = false,
  }) {
    return MocVideoState(
      status: status ?? this.status,
      handoffUrl: clearHandoffUrl ? null : (handoffUrl ?? this.handoffUrl),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
