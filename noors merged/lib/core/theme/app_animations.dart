import 'package:flutter/material.dart';

class AppAnimations {
  AppAnimations._();

  // Durations
  static const Duration quick = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration scanning = Duration(seconds: 2);

  // Curves
  static const Curve spring = Cubic(0.175, 0.885, 0.32, 1.1); // Dynamic spring curve
  static const Curve easeOutDecel = Cubic(0.0, 0.0, 0.2, 1.0);
  static const Curve easeInOut = Curves.easeInOut;
}
