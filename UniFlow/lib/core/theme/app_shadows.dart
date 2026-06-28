import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get glowBlue => [
        BoxShadow(
          color: AppColors.electricBlue.withOpacity(0.15),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];

  static List<BoxShadow> get glowCyan => [
        BoxShadow(
          color: AppColors.cyberCyan.withOpacity(0.15),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];

  static List<BoxShadow> get glowPurple => [
        BoxShadow(
          color: AppColors.purpleNeon.withOpacity(0.15),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];

  static List<BoxShadow> get glowDanger => [
        BoxShadow(
          color: AppColors.danger.withOpacity(0.15),
          blurRadius: 16,
          spreadRadius: 1,
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}
