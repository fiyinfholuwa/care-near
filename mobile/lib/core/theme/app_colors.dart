import 'package:flutter/material.dart';

/// Brand palette, shared with the Next.js landing page.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF0F766E);
  static const primaryDark = Color(0xFF115E59);
  static const accent = Color(0xFF14B8A6);
  static const mint = Color(0xFFCCFBF1);
  static const coral = Color(0xFFF97362);
  static const emergency = Color(0xFFDC2626);
  static const emergencySoft = Color(0xFFFEE2E2);
  static const amber = Color(0xFFF59E0B);
  static const amberSoft = Color(0xFFFEF3C7);
  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFDCFCE7);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFDBEAFE);

  static const ink = Color(0xFF0F172A);
  static const inkSoft = Color(0xFF475569);
  static const muted = Color(0xFF94A3B8);
  static const border = Color(0xFFE2E8F0);
  static const background = Color(0xFFF8FAFC);
  static const surface = Colors.white;

  static const heroGradient = LinearGradient(
    colors: [primaryDark, primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
