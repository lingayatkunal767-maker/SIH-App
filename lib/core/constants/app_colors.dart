// app_colors.dart
// Centralised color palette for the entire SIH App.
// Primary brand color: Deep Maroon/Burgundy #4B2127

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ─── Brand / Primary ──────────────────────────────────────────────────────
  /// Deep maroon — main brand accent, buttons, icons, highlights
  static const Color primary = Color(0xFF4B2127);

  /// Slightly lighter maroon for hover/pressed states
  static const Color primaryLight = Color(0xFF6B3039);

  /// Very dark maroon for headings / text
  static const Color primaryDark = Color(0xFF36151C);

  // ─── Backgrounds ─────────────────────────────────────────────────────────
  /// App-wide page background (warm pinkish white)
  static const Color bgPage = Color(0xFFFFF5F6);

  /// Card / surface background
  static const Color bgCard = Colors.white;

  /// Soft pink tint – used for chips, highlights
  static const Color bgSoftPink = Color(0xFFFBE9EB);

  /// Slightly warmer tint (used in Jago / payment screens)
  static const Color bgSoftPeach = Color(0xFFFBE9EB);

  // ─── Borders ─────────────────────────────────────────────────────────────
  static const Color border = Color(0xFFE5D5D8);

  // ─── Text ────────────────────────────────────────────────────────────────
  static const Color textDark = Color(0xFF36151C);
  static const Color textMid = Color(0xFF4B2127);
  static const Color textLight = Color(0xFF9E9E9E);
  static const Color textBody = Color(0xFF555555);

  // ─── Status / Semantic ───────────────────────────────────────────────────
  static const Color green = Color(0xFF2E7D32);
  static const Color greenBg = Color(0xFFE8F5E9);
  static const Color greenLight = Color(0xFF10B981);
  static const Color greenLightBg = Color(0xFFD1FAE5);

  static const Color orange = Color(0xFFE65100);
  static const Color orangeBg = Color(0xFFFFF3E0);

  static const Color red = Color(0xFFD32F2F);
  static const Color redBg = Color(0xFFFCE4EC);

  // ─── Miscellaneous ───────────────────────────────────────────────────────
  static const Color divider = Color(0xFFF5F5F5);
  static const Color iconGrey = Color(0xFF9E9E9E);
  static const Color chevronGrey = Color(0xFFD4D4D4);
}
