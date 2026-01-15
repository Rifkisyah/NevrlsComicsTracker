import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryLight = Color(0xFF0D9488);
  static const Color primaryDark = Color(0xFF14B8A6);

  static const Color backgroundLightStart = Color(0xFFE0F2FE);
  static const Color backgroundLightEnd = Color(0xFFF0F9FF);
  static const Color backgroundDarkStart = Color(0xFF0F172A);
  static const Color backgroundDarkEnd = Color(0xFF1E293B);

  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1E293B);

  static const Color textPrimaryLight = Color(0xFF1F2937);
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textSecondaryDark = Color(0xFF9CA3AF);

  static const Color mangaColor = Color(0xFFEF4444);
  static const Color manhwaColor = Color(0xFF3B82F6);
  static const Color manhuaColor = Color(0xFF8B5CF6);

  static const Color ongoingColor = Color(0xFF22C55E);
  static const Color finishedColor = Color(0xFF6B7280);
  static const Color hiatusColor = Color(0xFFF97316);
  static const Color stoppedColor = Color(0xFFEF4444);

  static const Color starColor = Color(0xFFF97316);
  static const Color errorColor = Color(0xFFEF4444);
  static const Color successColor = Color(0xFF22C55E);

  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'manga':
        return mangaColor;
      case 'manhwa':
        return manhwaColor;
      case 'manhua':
        return manhuaColor;
      default:
        return primaryLight;
    }
  }

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ongoing':
        return ongoingColor;
      case 'finish':
      case 'finished':
        return finishedColor;
      case 'hiatus':
        return hiatusColor;
      case 'stopped':
        return stoppedColor;
      default:
        return finishedColor;
    }
  }
}
