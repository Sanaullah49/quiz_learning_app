import 'package:equatable/equatable.dart';

import '../../../data/models/quiz_category.dart';
import '../../../data/models/quiz_question.dart';

enum QuizStatus {
  initial,
  loading,
  loaded,
  answering,
  answered,
  completed,
  error,
}

class QuizState extends Equatable {
  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int currentQuestionIndex;
  final int correctAnswers;
  final int totalAnswered;
  final String? selectedAnswer;
  final bool? isCorrect;
  final int remainingSeconds;
  final String? errorMessage;
  final int categoryIndex;
  final List<QuizCategory> categories;

  const QuizState({
    this.status = QuizStatus.initial,
    this.questions = const [],
    this.currentQuestionIndex = 0,
    this.correctAnswers = 0,
    this.totalAnswered = 0,
    this.selectedAnswer,
    this.isCorrect,
    this.remainingSeconds = 60,
    this.errorMessage,
    this.categoryIndex = 0,
    this.categories = const [],
  });

  QuizQuestion? get currentQuestion =>
      questions.isNotEmpty && currentQuestionIndex < questions.length
      ? questions[currentQuestionIndex]
      : null;

  double get questionProgress => questions.isNotEmpty
      ? (currentQuestionIndex + 1) / questions.length
      : 0.0;

  double get timerProgress => remainingSeconds / 60;

  int get totalQuestions => questions.length;

  bool get isLastQuestion => currentQuestionIndex >= questions.length - 1;

  int get scorePercentage => totalQuestions > 0
      ? ((correctAnswers / totalQuestions) * 100).round()
      : 0;

  QuizState copyWith({
    QuizStatus? status,
    List<QuizQuestion>? questions,
    int? currentQuestionIndex,
    int? correctAnswers,
    int? totalAnswered,
    String? selectedAnswer,
    bool? isCorrect,
    int? remainingSeconds,
    String? errorMessage,
    int? categoryIndex,
    List<QuizCategory>? categories,
    bool clearSelectedAnswer = false,
    bool clearIsCorrect = false,
    bool clearErrorMessage = false,
  }) {
    return QuizState(
      status: status ?? this.status,
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      totalAnswered: totalAnswered ?? this.totalAnswered,
      selectedAnswer: clearSelectedAnswer
          ? null
          : (selectedAnswer ?? this.selectedAnswer),
      isCorrect: clearIsCorrect ? null : (isCorrect ?? this.isCorrect),
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      categoryIndex: categoryIndex ?? this.categoryIndex,
      categories: categories ?? this.categories,
    );
  }

  @override
  List<Object?> get props => [
    status,
    questions,
    currentQuestionIndex,
    correctAnswers,
    totalAnswered,
    selectedAnswer,
    isCorrect,
    remainingSeconds,
    errorMessage,
    categoryIndex,
    categories,
  ];
}
