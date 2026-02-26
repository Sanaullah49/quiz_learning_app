import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/api_constants.dart';
import '../models/quiz_question.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException: $message (status: $statusCode)';
}

class ApiService {
  final http.Client client;

  ApiService({required this.client});

  Future<List<QuizQuestion>> fetchQuestions({
    required int categoryId,
    int amount = 10,
    String difficulty = 'easy',
    String? type,
  }) async {
    final url = ApiConstants.buildQuizUrl(
      amount: amount,
      categoryId: categoryId,
      difficulty: difficulty,
      type: type,
    );

    try {
      final response = await client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final responseCode = data['response_code'] as int;

        if (responseCode == 0) {
          final results = data['results'] as List;
          return results
              .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
              .toList();
        } else if (responseCode == 1) {
          throw ApiException(
            'Not enough questions available for this category.',
          );
        } else {
          throw ApiException('API returned error code: $responseCode');
        }
      } else {
        throw ApiException('Server error', statusCode: response.statusCode);
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Failed to fetch questions: ${e.toString()}');
    }
  }
}
