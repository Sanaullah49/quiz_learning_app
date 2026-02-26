import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';

class LocalStorageService {
  final SharedPreferences prefs;

  LocalStorageService({required this.prefs});

  static const String _userKey = 'user_data';
  static const String _categoryProgressKey = 'category_progress';

  Future<void> saveUser(UserModel user) async {
    await prefs.setString(_userKey, json.encode(user.toJson()));
  }

  UserModel? getUser() {
    final data = prefs.getString(_userKey);
    if (data != null) {
      return UserModel.fromJson(json.decode(data) as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> saveCategoryProgress(
    int categoryId,
    int completedQuestions,
    int bestScore,
  ) async {
    final key = '${_categoryProgressKey}_$categoryId';
    await prefs.setString(
      key,
      json.encode({
        'completedQuestions': completedQuestions,
        'bestScore': bestScore,
      }),
    );
  }

  Map<String, dynamic>? getCategoryProgress(int categoryId) {
    final key = '${_categoryProgressKey}_$categoryId';
    final data = prefs.getString(key);
    if (data != null) {
      return json.decode(data) as Map<String, dynamic>;
    }
    return null;
  }

  Future<void> clearAll() async {
    await prefs.clear();
  }
}
