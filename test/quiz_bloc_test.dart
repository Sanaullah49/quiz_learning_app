import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quiz_learning_app/data/models/quiz_category.dart';
import 'package:quiz_learning_app/data/models/quiz_question.dart';
import 'package:quiz_learning_app/data/repositories/quiz_repository.dart';
import 'package:quiz_learning_app/presentation/blocs/quiz/quiz_bloc.dart';
import 'package:quiz_learning_app/presentation/blocs/quiz/quiz_event.dart';
import 'package:quiz_learning_app/presentation/blocs/quiz/quiz_state.dart';

class MockQuizRepository extends Mock implements QuizRepository {}

void main() {
  late MockQuizRepository mockRepository;

  setUp(() {
    mockRepository = MockQuizRepository();
    when(
      () => mockRepository.getCategories(),
    ).thenReturn(QuizCategory.defaultCategories);
  });

  final testQuestions = [
    QuizQuestion(
      category: 'General Knowledge',
      type: QuestionType.multiple,
      difficulty: 'easy',
      question: 'What is 2+2?',
      correctAnswer: '4',
      incorrectAnswers: ['3', '5', '6'],
      shuffledOptions: ['3', '4', '5', '6'],
    ),
    QuizQuestion(
      category: 'General Knowledge',
      type: QuestionType.boolean_,
      difficulty: 'easy',
      question: 'The sky is blue?',
      correctAnswer: 'True',
      incorrectAnswers: ['False'],
      shuffledOptions: ['True', 'False'],
    ),
  ];

  group('QuizBloc', () {
    blocTest<QuizBloc, QuizState>(
      'emits [loading, loaded] when LoadQuiz is added successfully',
      build: () {
        when(
          () => mockRepository.getQuestions(
            categoryId: any(named: 'categoryId'),
            difficulty: any(named: 'difficulty'),
          ),
        ).thenAnswer((_) async => testQuestions);
        return QuizBloc(repository: mockRepository);
      },
      act: (bloc) => bloc.add(const LoadQuiz(categoryIndex: 0)),
      expect: () => [
        isA<QuizState>().having((s) => s.status, 'status', QuizStatus.loading),
        isA<QuizState>().having((s) => s.status, 'status', QuizStatus.loaded),
      ],
    );

    blocTest<QuizBloc, QuizState>(
      'emits [loading, error] when LoadQuiz fails',
      build: () {
        when(
          () => mockRepository.getQuestions(
            categoryId: any(named: 'categoryId'),
            difficulty: any(named: 'difficulty'),
          ),
        ).thenThrow(Exception('Network error'));
        return QuizBloc(repository: mockRepository);
      },
      act: (bloc) => bloc.add(const LoadQuiz(categoryIndex: 0)),
      expect: () => [
        isA<QuizState>().having((s) => s.status, 'status', QuizStatus.loading),
        isA<QuizState>().having((s) => s.status, 'status', QuizStatus.error),
      ],
    );

    blocTest<QuizBloc, QuizState>(
      'correctly answers a question',
      build: () {
        when(
          () => mockRepository.getQuestions(
            categoryId: any(named: 'categoryId'),
            difficulty: any(named: 'difficulty'),
          ),
        ).thenAnswer((_) async => testQuestions);
        return QuizBloc(repository: mockRepository);
      },
      act: (bloc) async {
        bloc.add(const LoadQuiz(categoryIndex: 0));
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const AnswerQuestion(selectedAnswer: '4'));
      },
      wait: const Duration(milliseconds: 200),
      verify: (bloc) {
        final state = bloc.state;
        expect(state.status, QuizStatus.answered);
        expect(state.isCorrect, true);
        expect(state.correctAnswers, 1);
        expect(state.selectedAnswer, '4');
      },
    );

    blocTest<QuizBloc, QuizState>(
      'incorrectly answers a question',
      build: () {
        when(
          () => mockRepository.getQuestions(
            categoryId: any(named: 'categoryId'),
            difficulty: any(named: 'difficulty'),
          ),
        ).thenAnswer((_) async => testQuestions);
        return QuizBloc(repository: mockRepository);
      },
      act: (bloc) async {
        bloc.add(const LoadQuiz(categoryIndex: 0));
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(const AnswerQuestion(selectedAnswer: '3'));
      },
      wait: const Duration(milliseconds: 200),
      verify: (bloc) {
        final state = bloc.state;
        expect(state.status, QuizStatus.answered);
        expect(state.isCorrect, false);
        expect(state.correctAnswers, 0);
      },
    );

    blocTest<QuizBloc, QuizState>(
      'handles time expired',
      build: () {
        when(
          () => mockRepository.getQuestions(
            categoryId: any(named: 'categoryId'),
            difficulty: any(named: 'difficulty'),
          ),
        ).thenAnswer((_) async => testQuestions);
        return QuizBloc(repository: mockRepository);
      },
      act: (bloc) async {
        bloc.add(const LoadQuiz(categoryIndex: 0));
        await Future.delayed(const Duration(milliseconds: 100));
        bloc.add(TimeExpired());
      },
      wait: const Duration(milliseconds: 200),
      verify: (bloc) {
        expect(bloc.state.status, QuizStatus.answered);
        expect(bloc.state.isCorrect, false);
        expect(bloc.state.selectedAnswer, null);
      },
    );

    test('QuizQuestion correctly identifies answer', () {
      final question = testQuestions[0];
      expect(question.isCorrect('4'), true);
      expect(question.isCorrect('3'), false);
      expect(question.isMultipleChoice, true);
    });

    test('QuizQuestion true/false type is handled', () {
      final question = testQuestions[1];
      expect(question.isTrueFalse, true);
      expect(question.isMultipleChoice, false);
      expect(question.isCorrect('True'), true);
    });
  });
}
