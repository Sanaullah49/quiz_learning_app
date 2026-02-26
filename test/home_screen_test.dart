import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_learning_app/data/models/quiz_category.dart';
import 'package:quiz_learning_app/data/models/user_model.dart';
import 'package:quiz_learning_app/presentation/widgets/category_card.dart';

void main() {
  group('CategoryCard Widget', () {
    testWidgets('displays category name and progress', (tester) async {
      final category = QuizCategory.defaultCategories[0];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryCard(category: category, index: 0, onTap: () {}),
          ),
        ),
      );

      expect(find.text('General Knowledge'), findsOneWidget);
      expect(find.text('10 Questions • EASY'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    });

    testWidgets('shows completed icon when category is completed', (
      tester,
    ) async {
      final category = QuizCategory.defaultCategories[0].copyWith(
        isCompleted: true,
        completedQuestions: 10,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryCard(category: category, index: 0, onTap: () {}),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      bool tapped = false;
      final category = QuizCategory.defaultCategories[0];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CategoryCard(
              category: category,
              index: 0,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CategoryCard));
      expect(tapped, true);
    });
  });

  group('UserModel', () {
    test('progress calculation is correct', () {
      final user = UserModel.defaultUser.copyWith(
        quizzesTaken: 3,
        totalQuizzes: 5,
      );
      expect(user.progress, 0.6);
    });

    test('rank label based on score', () {
      expect(
        UserModel.defaultUser.copyWith(totalScore: 0).rankLabel,
        'Beginner',
      );
      expect(
        UserModel.defaultUser.copyWith(totalScore: 15).rankLabel,
        'Intermediate',
      );
      expect(
        UserModel.defaultUser.copyWith(totalScore: 30).rankLabel,
        'Advanced',
      );
      expect(
        UserModel.defaultUser.copyWith(totalScore: 45).rankLabel,
        'Expert',
      );
    });

    test('serialization round-trip works', () {
      final user = UserModel.defaultUser;
      final json = user.toJson();
      final restored = UserModel.fromJson(json);
      expect(restored, user);
    });
  });
}
