import 'package:flutter/material.dart';

/// Centralized clinical color tokens derived directly from Dr. Muhammad Magdy Sakr's
/// 48-page PDF portfolio: Deep Clinical Navy, Crisp Alabaster, Warm Sand, and Radiograph Slate.
class AppColors {
  AppColors._();

  // Brand Primary — Deep Clinical Navy (PDF Cover & Section Headers)
  static const Color navy = Color(0xFF0A3161);
  static const Color navyDark = Color(0xFF061E3E);
  static const Color navyLight = Color(0xFF1A4B84);

  // Warm Clinical Sand / Champagne Accent (PDF Case Numbers & Sidebars)
  static const Color sand = Color(0xFFC2B19C);
  static const Color sandLight = Color(0xFFEAE3DA);
  static const Color sandSoft = Color(0xFFF4EFE8);

  // Clinical Surfaces (Crisp, airy, photography-first)
  static const Color background = Color(0xFFF6F8FA);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFEEF3F7);
  static const Color radiographSurface = Color(0xFF101622);

  // Borders & Dividers
  static const Color border = Color(0xFFDCE4EE);
  static const Color borderStrong = Color(0xFFB8C6D8);

  // Typography
  static const Color textPrimary = Color(0xFF0F1F33);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnDark = Color(0xFFF8FAFC);

  // Semantic Accents
  static const Color clinicalTeal = Color(0xFF0E7490);
  static const Color clinicalCoral = Color(0xFFC94A38);
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFB45309);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color infoSoft = Color(0xFFE0F2FE);
}
