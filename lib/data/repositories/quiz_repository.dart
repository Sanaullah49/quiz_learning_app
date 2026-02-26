import '../models/quiz_category.dart';
import '../models/quiz_question.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class QuizRepository {
  final ApiService apiService;
  final LocalStorageService localStorageService;

  QuizRepository({required this.apiService, required this.localStorageService});

  Future<List<QuizQuestion>> getQuestions({
    required int categoryId,
    int amount = 10,
    String difficulty = 'easy',
  }) async {
    return await apiService.fetchQuestions(
      categoryId: categoryId,
      amount: amount,
      difficulty: difficulty,
    );
  }

  List<QuizCategory> getCategories() {
    final categories = QuizCategory.defaultCategories;

    return categories.map((cat) {
      final progress = localStorageService.getCategoryProgress(cat.id);
      if (progress != null) {
        return cat.copyWith(
          completedQuestions: progress['completedQuestions'] as int,
          bestScore: progress['bestScore'] as int,
          isCompleted:
              (progress['completedQuestions'] as int) >= cat.totalQuestions,
        );
      }
      return cat;
    }).toList();
  }

  Future<void> saveCategoryProgress(
    int categoryId,
    int completedQuestions,
    int bestScore,
  ) async {
    await localStorageService.saveCategoryProgress(
      categoryId,
      completedQuestions,
      bestScore,
    );
  }
}
