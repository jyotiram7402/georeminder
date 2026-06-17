import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF5B5BF5);
  static const Color primaryDark = Color(0xFF4848D6);
  static const Color secondary = Color(0xFF22D3A0);
  static const Color accent = Color(0xFFFF8A65);

  static const Color lightBackground = Color(0xFFF7F7FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFDFDFE);
  static const Color lightText = Color(0xFF101116);
  static const Color lightSubtext = Color(0xFF6B7280);
  static const Color lightDivider = Color(0xFFE5E7EB);

  static const Color darkBackground = Color(0xFF0B0C10);
  static const Color darkSurface = Color(0xFF14161D);
  static const Color darkCard = Color(0xFF181B23);
  static const Color darkText = Color(0xFFF5F6FA);
  static const Color darkSubtext = Color(0xFF9CA3AF);
  static const Color darkDivider = Color(0xFF22252E);

  static const Color success = Color(0xFF22C55E);
  static const Color warning = Color(0xFFEAB308);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  static const Map<String, Color> categoryColors = {
    'shopping': Color(0xFFEC4899),
    'grocery': Color(0xFF22C55E),
    'hardware': Color(0xFFF59E0B),
    'office': Color(0xFF3B82F6),
    'medical': Color(0xFFEF4444),
    'personal': Color(0xFF8B5CF6),
    'travel': Color(0xFF06B6D4),
    'other': Color(0xFF6B7280),
  };
}
