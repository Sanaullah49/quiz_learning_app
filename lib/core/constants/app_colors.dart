import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryDark = Color(0xFF5A52D5);
  static const Color secondary = Color(0xFFFF6584);
  static const Color accent = Color(0xFF00D2FF);

  static const Color correct = Color(0xFF4CAF50);
  static const Color incorrect = Color(0xFFF44336);

  static const Color backgroundLight = Color(0xFFF5F7FB);
  static const Color backgroundDark = Color(0xFF1A1A2E);

  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF16213E);

  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textLight = Colors.white;

  static const Color timerWarning = Color(0xFFFF9800);
  static const Color timerDanger = Color(0xFFF44336);

  static const List<Color> categoryColors = [
    Color(0xFF6C63FF),
    Color(0xFFFF6584),
    Color(0xFF00D2FF),
    Color(0xFFFFBE76),
    Color(0xFF78E08F),
  ];

  static const List<List<Color>> categoryGradients = [
    [Color(0xFF6C63FF), Color(0xFF5A52D5)],
    [Color(0xFFFF6584), Color(0xFFE84393)],
    [Color(0xFF00D2FF), Color(0xFF0097E6)],
    [Color(0xFFFFBE76), Color(0xFFF0932B)],
    [Color(0xFF78E08F), Color(0xFF38ADA9)],
  ];
}
