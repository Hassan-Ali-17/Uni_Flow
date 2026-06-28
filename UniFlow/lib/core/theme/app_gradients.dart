import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppGradients {
  AppGradients._();

  static const LinearGradient spaceBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      AppColors.backgroundGradStart,
      AppColors.backgroundGradEnd,
    ],
  );

  static const LinearGradient blueCyan = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.electricBlue,
      AppColors.cyberCyan,
    ],
  );

  static const LinearGradient purpleMagenta = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      AppColors.purpleNeon,
      AppColors.accentMagenta,
    ],
  );

  static LinearGradient glassBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Colors.white.withOpacity(0.12),
      Colors.white.withOpacity(0.02),
    ],
  );

  static LinearGradient neonBorder(Color mainColor) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          mainColor.withOpacity(0.4),
          mainColor.withOpacity(0.05),
        ],
      );
}
