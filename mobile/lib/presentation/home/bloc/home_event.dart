part of 'home_bloc.dart';

sealed class HomeEvent {
  const HomeEvent();
}

class GoToMocVideoEvent extends HomeEvent {
  const GoToMocVideoEvent();
}
