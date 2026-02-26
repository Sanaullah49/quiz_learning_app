import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/repositories/quiz_repository.dart';
import 'quiz_event.dart';
import 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizRepository repository;

  QuizBloc({required this.repository})
    : super(QuizState(categories: repository.getCategories())) {
    on<LoadQuiz>(_onLoadQuiz);
    on<AnswerQuestion>(_onAnswerQuestion);
    on<NextQuestion>(_onNextQuestion);
    on<TimerTick>(_onTimerTick);
    on<TimeExpired>(_onTimeExpired);
    on<ResetQuiz>(_onResetQuiz);
  }

  Future<void> _onLoadQuiz(LoadQuiz event, Emitter<QuizState> emit) async {
    emit(
      state.copyWith(
        status: QuizStatus.loading,
        categoryIndex: event.categoryIndex,
        clearErrorMessage: true,
      ),
    );

    try {
      final categories = repository.getCategories();
      final category = categories[event.categoryIndex];
      final questions = await repository.getQuestions(
        categoryId: category.apiCategoryId,
        difficulty: category.difficulty,
      );

      emit(
        state.copyWith(
          status: QuizStatus.loaded,
          questions: questions,
          currentQuestionIndex: 0,
          correctAnswers: 0,
          totalAnswered: 0,
          remainingSeconds: 60,
          categories: categories,
          clearSelectedAnswer: true,
          clearIsCorrect: true,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(status: QuizStatus.error, errorMessage: e.toString()),
      );
    }
  }

  void _onAnswerQuestion(AnswerQuestion event, Emitter<QuizState> emit) {
    if (state.status == QuizStatus.answered) return;

    final currentQuestion = state.currentQuestion;
    if (currentQuestion == null) return;

    final isCorrect = currentQuestion.isCorrect(event.selectedAnswer);

    emit(
      state.copyWith(
        status: QuizStatus.answered,
        selectedAnswer: event.selectedAnswer,
        isCorrect: isCorrect,
        correctAnswers: isCorrect
            ? state.correctAnswers + 1
            : state.correctAnswers,
        totalAnswered: state.totalAnswered + 1,
      ),
    );
  }

  void _onNextQuestion(NextQuestion event, Emitter<QuizState> emit) {
    if (state.isLastQuestion) {
      final category = state.categories[state.categoryIndex];
      repository.saveCategoryProgress(
        category.id,
        state.totalAnswered,
        state.correctAnswers,
      );

      final updatedCategories = repository.getCategories();

      emit(
        state.copyWith(
          status: QuizStatus.completed,
          categories: updatedCategories,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: QuizStatus.loaded,
          currentQuestionIndex: state.currentQuestionIndex + 1,
          remainingSeconds: 60,
          clearSelectedAnswer: true,
          clearIsCorrect: true,
        ),
      );
    }
  }

  void _onTimerTick(TimerTick event, Emitter<QuizState> emit) {
    if (state.status == QuizStatus.loaded) {
      emit(state.copyWith(remainingSeconds: event.remainingSeconds));
    }
  }

  void _onTimeExpired(TimeExpired event, Emitter<QuizState> emit) {
    if (state.status == QuizStatus.loaded) {
      emit(
        state.copyWith(
          status: QuizStatus.answered,
          isCorrect: false,
          totalAnswered: state.totalAnswered + 1,
        ),
      );
    }
  }

  void _onResetQuiz(ResetQuiz event, Emitter<QuizState> emit) {
    final categories = repository.getCategories();
    emit(const QuizState().copyWith(categories: categories));
  }
}
