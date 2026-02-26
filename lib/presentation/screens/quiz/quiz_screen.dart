import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../blocs/quiz/quiz_bloc.dart';
import '../../blocs/quiz/quiz_event.dart';
import '../../blocs/quiz/quiz_state.dart';
import '../../widgets/option_tile.dart';
import '../../widgets/question_progress_bar.dart';
import '../../widgets/timer_bar.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> with TickerProviderStateMixin {
  Timer? _questionTimer;
  int _remainingSeconds = 60;
  late AnimationController _questionAnimController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _questionAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(1.0, 0.0), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _questionAnimController,
            curve: Curves.easeOutCubic,
          ),
        );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _questionAnimController, curve: Curves.easeIn),
    );
    _startTimer();
    _questionAnimController.forward();
  }

  void _startTimer() {
    _remainingSeconds = 60;
    _questionTimer?.cancel();
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() {
          _remainingSeconds--;
        });
        context.read<QuizBloc>().add(
          TimerTick(remainingSeconds: _remainingSeconds),
        );
      } else {
        timer.cancel();
        context.read<QuizBloc>().add(TimeExpired());
      }
    });
  }

  void _stopTimer() {
    _questionTimer?.cancel();
  }

  void _onAnswerSelected(String answer) {
    _stopTimer();
    context.read<QuizBloc>().add(AnswerQuestion(selectedAnswer: answer));
  }

  void _moveToNext(QuizBloc quizBloc) {
    _questionAnimController.reset();
    _questionAnimController.forward();
    _startTimer();
    quizBloc.add(NextQuestion());
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    _questionAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuizBloc, QuizState>(
      listener: (context, state) {
        if (state.status == QuizStatus.answered) {
          _stopTimer();
          final quizBloc = context.read<QuizBloc>();
          Future.delayed(const Duration(seconds: 1), () {
            if (!mounted) return;
            if (state.isLastQuestion) {
              quizBloc.add(NextQuestion());
            } else {
              _moveToNext(quizBloc);
            }
          });
        }
        if (state.status == QuizStatus.completed) {
          context.goNamed('result');
        }
        if (state.status == QuizStatus.error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage ?? 'Error'),
              backgroundColor: AppColors.incorrect,
            ),
          );
          context.go('/home');
        }
      },
      builder: (context, state) {
        if (state.status == QuizStatus.loading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final question = state.currentQuestion;
        if (question == null) {
          return const Scaffold(
            body: Center(child: Text('No questions loaded')),
          );
        }

        final isAnswered = state.status == QuizStatus.answered;

        return Scaffold(
          backgroundColor: AppColors.backgroundLight,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 600;
                final horizontalPadding = isWide ? 80.0 : 20.0;
                final maxContentWidth = isWide ? 700.0 : double.infinity;

                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxContentWidth),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                            vertical: 16,
                          ),
                          child: QuestionProgressBar(
                            currentQuestion: state.currentQuestionIndex + 1,
                            totalQuestions: state.totalQuestions,
                            progress: state.questionProgress,
                          ),
                        ),

                        Expanded(
                          child: SlideTransition(
                            position: _slideAnimation,
                            child: FadeTransition(
                              opacity: _fadeAnimation,
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: horizontalPadding,
                                ),
                                child: SingleChildScrollView(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      const SizedBox(height: 20),

                                      _buildTypeBadge(
                                        question.isMultipleChoice,
                                      ),

                                      const SizedBox(height: 16),

                                      Container(
                                        padding: const EdgeInsets.all(24),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(
                                                alpha: 0.05,
                                              ),
                                              blurRadius: 20,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          question.question,
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                            height: 1.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),

                                      const SizedBox(height: 24),

                                      if (isAnswered)
                                        _buildFeedbackLabel(state),

                                      if (isAnswered)
                                        const SizedBox(height: 16),

                                      ...question.shuffledOptions.map(
                                        (option) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 12,
                                          ),
                                          child: OptionTile(
                                            option: option,
                                            isSelected:
                                                state.selectedAnswer == option,
                                            isCorrectAnswer:
                                                option ==
                                                question.correctAnswer,
                                            isAnswered: isAnswered,
                                            isTimedOut:
                                                isAnswered &&
                                                state.selectedAnswer == null,
                                            onTap: isAnswered
                                                ? null
                                                : () =>
                                                      _onAnswerSelected(option),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                          ),
                          child: TimerBar(
                            remainingSeconds: _remainingSeconds,
                            totalSeconds: 60,
                            isPaused: isAnswered,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeBadge(bool isMultipleChoice) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isMultipleChoice
              ? AppColors.primary.withValues(alpha: 0.1)
              : AppColors.accent.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isMultipleChoice
                ? AppColors.primary.withValues(alpha: 0.3)
                : AppColors.accent.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isMultipleChoice ? Icons.list_rounded : Icons.toggle_on_rounded,
              size: 16,
              color: isMultipleChoice ? AppColors.primary : AppColors.accent,
            ),
            const SizedBox(width: 6),
            Text(
              isMultipleChoice ? 'Multiple Choice' : 'True / False',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isMultipleChoice ? AppColors.primary : AppColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackLabel(QuizState state) {
    final isCorrect = state.isCorrect ?? false;
    final isTimedOut = state.selectedAnswer == null;

    String text;
    Color color;
    IconData icon;

    if (isTimedOut) {
      text = "Time's Up! ⏰";
      color = AppColors.timerWarning;
      icon = Icons.timer_off_rounded;
    } else if (isCorrect) {
      text = 'Correct! 🎉';
      color = AppColors.correct;
      icon = Icons.check_circle_rounded;
    } else {
      text = 'Incorrect! 😞';
      color = AppColors.incorrect;
      icon = Icons.cancel_rounded;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
