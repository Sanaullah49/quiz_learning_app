import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../data/models/quiz_category.dart';
import '../../blocs/quiz/quiz_bloc.dart';
import '../../blocs/quiz/quiz_event.dart';
import '../../blocs/quiz/quiz_state.dart';
import '../../blocs/user/user_bloc.dart';
import '../../blocs/user/user_state.dart';
import '../../widgets/category_card.dart';
import '../../widgets/user_header.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<QuizBloc>().add(ResetQuiz());
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isWide ? 40 : 20,
                      vertical: 16,
                    ),
                    child: const UserHeader(),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 40 : 20),
                    child: _buildStatsRow(context),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: isWide ? 40 : 20,
                      right: isWide ? 40 : 20,
                      top: 24,
                      bottom: 12,
                    ),
                    child: Text(
                      'Quiz Categories',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                _buildCategoryList(context, isWide),
                const SliverToBoxAdapter(child: SizedBox(height: 20)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return BlocBuilder<UserBloc, UserState>(
      builder: (context, state) {
        if (state is UserLoaded) {
          final user = state.user;
          final scoreCard = _StatCard(
            icon: Icons.stars_rounded,
            label: 'Score',
            value: '${user.totalScore}',
            color: AppColors.primary,
          );
          final rankCard = _StatCard(
            icon: Icons.emoji_events_rounded,
            label: 'Rank',
            value: user.rankLabel,
            color: AppColors.secondary,
          );
          final quizzesCard = _StatCard(
            icon: Icons.quiz_rounded,
            label: 'Quizzes',
            value: '${user.quizzesTaken}/${user.totalQuizzes}',
            color: AppColors.accent,
          );

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 460) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: scoreCard),
                        const SizedBox(width: 12),
                        Expanded(child: rankCard),
                      ],
                    ),
                    const SizedBox(height: 12),
                    quizzesCard,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: scoreCard),
                  const SizedBox(width: 12),
                  Expanded(child: rankCard),
                  const SizedBox(width: 12),
                  Expanded(child: quizzesCard),
                ],
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCategoryList(BuildContext context, bool isWide) {
    return BlocBuilder<QuizBloc, QuizState>(
      builder: (context, state) {
        final categories = state.categories.isEmpty
            ? QuizCategory.defaultCategories
            : state.categories;

        if (isWide) {
          return SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 400,
                childAspectRatio: 2.5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => CategoryCard(
                  category: categories[index],
                  index: index,
                  onTap: () => _onCategoryTap(context, index),
                ),
                childCount: categories.length,
              ),
            ),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: CategoryCard(
                  category: categories[index],
                  index: index,
                  onTap: () => _onCategoryTap(context, index),
                ),
              ),
              childCount: categories.length,
            ),
          ),
        );
      },
    );
  }

  void _onCategoryTap(BuildContext context, int index) {
    context.read<QuizBloc>().add(LoadQuiz(categoryIndex: index));
    context.pushNamed(
      'countdown',
      pathParameters: {'categoryIndex': index.toString()},
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          SizedBox(
            height: 24,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
