import 'package:equatable/equatable.dart';

abstract class QuizEvent extends Equatable {
  const QuizEvent();

  @override
  List<Object?> get props => [];
}

class LoadQuiz extends QuizEvent {
  final int categoryIndex;

  const LoadQuiz({required this.categoryIndex});

  @override
  List<Object?> get props => [categoryIndex];
}

class AnswerQuestion extends QuizEvent {
  final String selectedAnswer;

  const AnswerQuestion({required this.selectedAnswer});

  @override
  List<Object?> get props => [selectedAnswer];
}

class NextQuestion extends QuizEvent {}

class TimerTick extends QuizEvent {
  final int remainingSeconds;

  const TimerTick({required this.remainingSeconds});

  @override
  List<Object?> get props => [remainingSeconds];
}

class TimeExpired extends QuizEvent {}

class ResetQuiz extends QuizEvent {}
