part of 'home_bloc.dart';

enum HomeStateEnum { initial, loading, success, fail }

class HomeState {
  HomeState({this.signInState = HomeStateEnum.initial});

  final HomeStateEnum signInState;

  HomeState copyWith({HomeStateEnum? signInState}) {
    return HomeState(signInState: signInState ?? this.signInState);
  }
}
