import 'package:equatable/equatable.dart';

import '../../core/constants/api_constants.dart';

class QuizCategory extends Equatable {
  final int id;
  final String name;
  final String icon;
  final int apiCategoryId;
  final String difficulty;
  final int totalQuestions;
  final int completedQuestions;
  final int bestScore;
  final bool isCompleted;

  const QuizCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.apiCategoryId,
    this.difficulty = 'easy',
    this.totalQuestions = 10,
    this.completedQuestions = 0,
    this.bestScore = 0,
    this.isCompleted = false,
  });

  String get apiUrl => ApiConstants.buildQuizUrl(
    amount: totalQuestions,
    categoryId: apiCategoryId,
    difficulty: difficulty,
  );

  double get progress =>
      totalQuestions > 0 ? completedQuestions / totalQuestions : 0.0;

  QuizCategory copyWith({
    int? id,
    String? name,
    String? icon,
    int? apiCategoryId,
    String? difficulty,
    int? totalQuestions,
    int? completedQuestions,
    int? bestScore,
    bool? isCompleted,
  }) {
    return QuizCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      apiCategoryId: apiCategoryId ?? this.apiCategoryId,
      difficulty: difficulty ?? this.difficulty,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      completedQuestions: completedQuestions ?? this.completedQuestions,
      bestScore: bestScore ?? this.bestScore,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    icon,
    apiCategoryId,
    difficulty,
    totalQuestions,
    completedQuestions,
    bestScore,
    isCompleted,
  ];

  static List<QuizCategory> defaultCategories = [
    const QuizCategory(
      id: 0,
      name: 'General Knowledge',
      icon: '🧠',
      apiCategoryId: 9,
      difficulty: 'easy',
    ),
    const QuizCategory(
      id: 1,
      name: 'Mathematics',
      icon: '📐',
      apiCategoryId: 19,
      difficulty: 'easy',
    ),
    const QuizCategory(
      id: 2,
      name: 'English',
      icon: '📚',
      apiCategoryId: 10,
      difficulty: 'easy',
    ),
    const QuizCategory(
      id: 3,
      name: 'Science & Nature',
      icon: '🔬',
      apiCategoryId: 17,
      difficulty: 'easy',
    ),
    const QuizCategory(
      id: 4,
      name: 'History',
      icon: '📜',
      apiCategoryId: 23,
      difficulty: 'easy',
    ),
  ];
}
