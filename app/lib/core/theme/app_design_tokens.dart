import 'package:flutter/material.dart';

class AppColors {
  static const Color bgTop = Color(0xFFF6F7FA);
  static const Color bgBottom = Color(0xFFEDE7EA);
  static const Color primary = Color(0xFF8E9DC5);
  static const Color primaryDark = Color(0xFF5F709F);
  static const Color surface = Color(0xFFFDFDFD);
  static const Color stroke = Color(0xFFB8C1DB);
  static const Color textPrimary = Color(0xFF172033);
  static const Color textMuted = Color(0xFF6F7892);
  static const Color success = Color(0xFF58C96B);
  static const Color danger = Color(0xFFD33A3A);
}

class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  static const BorderRadius buttonPill = BorderRadius.all(Radius.circular(24));
  static const BorderRadius card = BorderRadius.all(Radius.circular(20));
  static const BorderRadius input = BorderRadius.all(Radius.circular(18));
}

class AppTextStyles {
  static const TextStyle title = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle heading = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  static const TextStyle bodyMuted = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );
}
