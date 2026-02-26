import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../core/constants/app_colors.dart';
import '../../blocs/quiz/quiz_bloc.dart';
import '../../blocs/quiz/quiz_event.dart';
import '../../blocs/quiz/quiz_state.dart';
import '../../blocs/user/user_bloc.dart';
import '../../blocs/user/user_event.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scoreAnimation;
  bool _hasUpdatedUser = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _scoreAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasUpdatedUser) {
        _hasUpdatedUser = true;
        final quizState = context.read<QuizBloc>().state;
        context.read<UserBloc>().add(
          UpdateUserScore(scoreToAdd: quizState.correctAnswers),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizBloc, QuizState>(
      builder: (context, state) {
        final percentage = state.scorePercentage;
        final correct = state.correctAnswers;
        final total = state.totalQuestions;
        final isGreat = percentage >= 70;
        final isGood = percentage >= 40;

        String emoji;
        String message;
        Color mainColor;

        if (isGreat) {
          emoji = '🏆';
          message = 'Excellent!';
          mainColor = AppColors.correct;
        } else if (isGood) {
          emoji = '👏';
          message = 'Good Job!';
          mainColor = AppColors.timerWarning;
        } else {
          emoji = '💪';
          message = 'Keep Trying!';
          mainColor = AppColors.incorrect;
        }

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              context.read<QuizBloc>().add(ResetQuiz());
              context.go('/home');
            }
          },
          child: Scaffold(
            backgroundColor: AppColors.backgroundLight,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth > 600;

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 500),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 40.0 : 24.0,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(emoji, style: const TextStyle(fontSize: 64)),
                            const SizedBox(height: 16),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: mainColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Quiz Complete',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 40),
                            AnimatedBuilder(
                              animation: _scoreAnimation,
                              builder: (context, _) {
                                final animatedPercent =
                                    _scoreAnimation.value * (percentage / 100);
                                return CircularPercentIndicator(
                                  radius: 80,
                                  lineWidth: 12,
                                  percent: animatedPercent.clamp(0.0, 1.0),
                                  center: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${(animatedPercent * 100).round()}%',
                                        style: TextStyle(
                                          fontSize: 36,
                                          fontWeight: FontWeight.bold,
                                          color: mainColor,
                                        ),
                                      ),
                                      Text(
                                        '$correct/$total',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  progressColor: mainColor,
                                  backgroundColor: mainColor.withValues(
                                    alpha: 0.15,
                                  ),
                                  circularStrokeCap: CircularStrokeCap.round,
                                  animation: false,
                                );
                              },
                            ),
                            const SizedBox(height: 40),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _ResultStat(
                                  label: 'Correct',
                                  value: '$correct',
                                  color: AppColors.correct,
                                  icon: Icons.check_circle_outline_rounded,
                                ),
                                _ResultStat(
                                  label: 'Incorrect',
                                  value: '${total - correct}',
                                  color: AppColors.incorrect,
                                  icon: Icons.highlight_off_rounded,
                                ),
                                _ResultStat(
                                  label: 'Score',
                                  value: '+$correct',
                                  color: AppColors.primary,
                                  icon: Icons.stars_rounded,
                                ),
                              ],
                            ),
                            const SizedBox(height: 48),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  context.read<QuizBloc>().add(ResetQuiz());
                                  context.go('/home');
                                },
                                icon: const Icon(Icons.home_rounded),
                                label: const Text('Back to Home'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _ResultStat({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
