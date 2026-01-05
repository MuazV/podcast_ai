import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryPurple = Color(0xFF5B21B6);
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color accentAmber = Color(0xFFF59E0B);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryPurple, primaryBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentAmber, Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Background Colors
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color backgroundDark = Color(0xFF111827);
  
  // Text Colors
  static const Color textDark = Color(0xFF1F2937);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textGray = Color(0xFF6B7280);
  static const Color textLightGray = Color(0xFF9CA3AF);
  
  // Card & Surface
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1F2937);
  
  // Divider
  static const Color divider = Color(0xFFE5E7EB);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);
  
  // Opacity Variations
  static Color primaryPurpleLight = primaryPurple.withOpacity(0.1);
  static Color primaryPurpleMedium = primaryPurple.withOpacity(0.3);
  
  static Color whiteOpacity10 = Colors.white.withOpacity(0.1);
  static Color whiteOpacity20 = Colors.white.withOpacity(0.2);
  static Color whiteOpacity30 = Colors.white.withOpacity(0.3);
  
  static Color blackOpacity10 = Colors.black.withOpacity(0.1);
  static Color blackOpacity20 = Colors.black.withOpacity(0.2);
}
