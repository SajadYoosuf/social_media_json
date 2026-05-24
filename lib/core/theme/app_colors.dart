import 'package:flutter/material.dart';

/// All color tokens for the app.
class AppColors {
  AppColors._();

  // Background hierarchy
  static const Color background = Color(0xFF0F1117);
  static const Color surface = Color(0xFF1A1D24);
  static const Color surfaceVariant = Color(0xFF1E2130);
  static const Color cardBorder = Color(0xFF21262D);

  // Brand accents
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryLight = Color(0xFF8B85FF);
  static const Color primaryContainer = Color(0x226C63FF);

  static const Color like = Color(0xFFFF6B9D);
  static const Color likeContainer = Color(0x22FF6B9D);

  static const Color retweet = Color(0xFF4ADE80);
  static const Color retweetContainer = Color(0x224ADE80);

  static const Color comment = Color(0xFF60A5FA);
  static const Color commentContainer = Color(0x2260A5FA);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF4B5563);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Status
  static const Color online = Color(0xFF4ADE80);
  static const Color error = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFFBBF24);

  // Divider
  static const Color divider = Color(0xFF21262D);

  // Shimmer
  static const Color shimmerBase = Color(0xFF1E2130);
  static const Color shimmerHighlight = Color(0xFF2D3142);
}
