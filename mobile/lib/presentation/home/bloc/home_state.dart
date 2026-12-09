part of 'home_bloc.dart';

enum HomeStateEnum { initial, loading, success, fail }

class HomeState {
  HomeState({this.signInState = HomeStateEnum.initial, this.handoffEntity});
  final HomeStateEnum signInState;
  final HandoffEntity? handoffEntity;

  HomeState copyWith({HomeStateEnum? signInState, HandoffEntity? handoffEntity}) {
    return HomeState(
      signInState: signInState ?? this.signInState,
      handoffEntity: handoffEntity ?? this.handoffEntity,
    );
  }
}
