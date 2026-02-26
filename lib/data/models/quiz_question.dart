import 'package:equatable/equatable.dart';

import '../../core/utils/html_decoder.dart';

enum QuestionType { multiple, boolean_ }

class QuizQuestion extends Equatable {
  final String category;
  final QuestionType type;
  final String difficulty;
  final String question;
  final String correctAnswer;
  final List<String> incorrectAnswers;
  final List<String> shuffledOptions;

  QuizQuestion({
    required this.category,
    required this.type,
    required this.difficulty,
    required this.question,
    required this.correctAnswer,
    required this.incorrectAnswers,
    List<String>? shuffledOptions,
  }) : shuffledOptions =
           shuffledOptions ?? _shuffleOptions(correctAnswer, incorrectAnswers);

  static List<String> _shuffleOptions(String correct, List<String> incorrect) {
    final options = [...incorrect, correct];
    options.shuffle();
    return options;
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final type = json['type'] == 'multiple'
        ? QuestionType.multiple
        : QuestionType.boolean_;

    final correctAnswer = HtmlDecoder.decodeHtml(
      json['correct_answer'] as String,
    );
    final incorrectAnswers = (json['incorrect_answers'] as List)
        .map((e) => HtmlDecoder.decodeHtml(e as String))
        .toList();

    return QuizQuestion(
      category: HtmlDecoder.decodeHtml(json['category'] as String),
      type: type,
      difficulty: json['difficulty'] as String,
      question: HtmlDecoder.decodeHtml(json['question'] as String),
      correctAnswer: correctAnswer,
      incorrectAnswers: incorrectAnswers,
    );
  }

  bool isCorrect(String answer) => answer == correctAnswer;

  bool get isMultipleChoice => type == QuestionType.multiple;
  bool get isTrueFalse => type == QuestionType.boolean_;

  @override
  List<Object?> get props => [
    category,
    type,
    difficulty,
    question,
    correctAnswer,
    incorrectAnswers,
  ];
}
