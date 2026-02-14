
import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Colors
  static const Color primary = Color(0xFF2C3E50);
  static const Color primaryDark = Color(0xFF1A252F);
  static const Color primaryLight = Color(0xFF34495E);

  // Accent Colors
  static const Color accent = Color(0xFF3498DB);
  static const Color accentLight = Color(0xFF5DADE2);

  // Background Colors
  static const Color background = Color(0xFFF5F6FA);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF1E272E);

  // Message Colors
  static const Color sentMessageBg = Color(0xFF2C3E50);
  static const Color receivedMessageBg = Color(0xFFECF0F1);
  static const Color sentMessageText = Color(0xFFFFFFFF);
  static const Color receivedMessageText = Color(0xFF2C3E50);

  // Text Colors
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFBDC3C7);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status Colors
  static const Color success = Color(0xFF27AE60);
  static const Color error = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFF39C12);
  static const Color info = Color(0xFF3498DB);

  // Online/Offline Indicator
  static const Color online = Color(0xFF2ECC71);
  static const Color offline = Color(0xFF95A5A6);

  // Border Colors
  static const Color border = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFECF0F1);

  // Divider
  static const Color divider = Color(0xFFBDC3C7);

  // Shimmer Colors
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Icon Colors
  static const Color iconPrimary = Color(0xFF2C3E50);
  static const Color iconSecondary = Color(0xFF7F8C8D);

  // Star/Pin Color
  static const Color star = Color(0xFFF39C12);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      primary, // #2C3E50
      accent,  // #3498DB
    ],
  );

  // AppColors class mein ye add karein
  static const Color interactiveGradientStart = Color(0xFF6A11CB); // Vibrant Purple
  static const Color interactiveGradientEnd = Color(0xFF2575FC);   // Bright Blue

  static const LinearGradient interactiveGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      interactiveGradientStart,
      interactiveGradientEnd,
    ],
  );

// Glassmorphism effect ke liye white with opacity
  static Color glassWhite = Colors.white.withOpacity(0.12);
  // ✨ White container ko interactive banane ke liye halka sa bluish-white gradient
  static const LinearGradient interactiveListGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFFFFFFF), // Pure White top par
      Color(0xFFF0F4F8), // Halka sa Blue/Grey tint niche
    ],
  );

// ✨ Header ke liye zyada vibrant gradient
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E3799), // Deep Blue
      Color(0xFF3867d6), // Royal Blue
    ],
  );
}
