class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://opentdb.com';
  static const String apiPath = '/api.php';

  static String buildQuizUrl({
    required int amount,
    required int categoryId,
    String difficulty = 'easy',
    String? type,
  }) {
    final buffer = StringBuffer(
      '$baseUrl$apiPath?amount=$amount&category=$categoryId&difficulty=$difficulty',
    );
    if (type != null) {
      buffer.write('&type=$type');
    }
    return buffer.toString();
  }
}
