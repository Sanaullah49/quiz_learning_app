import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_colors.dart';
import '../../blocs/user/user_bloc.dart';
import '../../blocs/user/user_state.dart';

class RanksScreen extends StatelessWidget {
  const RanksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Leaderboard',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Track your standing against other learners.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: BlocBuilder<UserBloc, UserState>(
                builder: (context, state) {
                  if (state is! UserLoaded) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final user = state.user;
                  final entries = [
                    _RankEntry(
                      name: 'Maya Chen',
                      score: 58,
                      isCurrentUser: false,
                    ),
                    _RankEntry(
                      name: 'Liam Costa',
                      score: 52,
                      isCurrentUser: false,
                    ),
                    _RankEntry(
                      name: user.name,
                      score: user.totalScore,
                      isCurrentUser: true,
                    ),
                    _RankEntry(
                      name: 'Noah King',
                      score: 31,
                      isCurrentUser: false,
                    ),
                    _RankEntry(
                      name: 'Sofia Rivera',
                      score: 26,
                      isCurrentUser: false,
                    ),
                  ]..sort((a, b) => b.score.compareTo(a.score));

                  return ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: entry.isCurrentUser
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: entry.isCurrentUser
                                ? AppColors.primary.withValues(alpha: 0.4)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: entry.isCurrentUser
                                  ? AppColors.primary
                                  : AppColors.textSecondary.withValues(
                                      alpha: 0.2,
                                    ),
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                entry.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: entry.isCurrentUser
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${entry.score} pts',
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankEntry {
  final String name;
  final int score;
  final bool isCurrentUser;

  _RankEntry({
    required this.name,
    required this.score,
    required this.isCurrentUser,
  });
}
