import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const Color primary       = Color(0xFF1565C0);
  static const Color primaryLight  = Color(0xFF1E88E5);
  static const Color secondary     = Color(0xFF2E7D32);
  static const Color accent        = Color(0xFFFF6F00);
  static const Color background    = Color(0xFFF4F6F9);
  static const Color surface       = Color(0xFFFFFFFF);
  static const Color card          = Color(0xFFFFFFFF);
  static const Color divider       = Color(0xFFEEEEEE);
  static const Color textPrimary   = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textHint      = Color(0xFFBDBDBD);
  static const Color success       = Color(0xFF22C55E);
  static const Color error         = Color(0xFFEF4444);
  static const Color warning       = Color(0xFFF59E0B);
  static const Color info          = Color(0xFF3B82F6);
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}
