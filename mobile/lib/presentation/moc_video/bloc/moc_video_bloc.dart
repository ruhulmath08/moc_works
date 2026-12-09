import 'package:flutter_bloc/flutter_bloc.dart';

part 'moc_video_event.dart';

part 'moc_video_state.dart';

class MocVideoBloc extends Bloc<MocVideoEvent, MocVideoState> {
  MocVideoBloc() : super(MocVideoState()) {
    on<MocVideoEvent>((event, emit) {
      // TODO: implement event handler
    });
  }
}
