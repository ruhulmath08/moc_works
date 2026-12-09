part of 'moc_video_bloc.dart';

sealed class MocVideoEvent {
  const MocVideoEvent();
}

class MocVideoOpened extends MocVideoEvent {
  const MocVideoOpened(this.handoffEntity);

  final HandoffEntity handoffEntity;
}

/// Web session timed out and the WebView navigated (or tried to) to login.
class MocVideoSessionExpired extends MocVideoEvent {
  const MocVideoSessionExpired();
}
