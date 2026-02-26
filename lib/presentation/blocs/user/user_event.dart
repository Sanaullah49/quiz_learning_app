import 'package:equatable/equatable.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

class LoadUser extends UserEvent {}

class UpdateUserScore extends UserEvent {
  final int scoreToAdd;
  final bool quizCompleted;

  const UpdateUserScore({required this.scoreToAdd, this.quizCompleted = true});

  @override
  List<Object?> get props => [scoreToAdd, quizCompleted];
}

class ResetUser extends UserEvent {}
