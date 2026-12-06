import 'package:flutter/material.dart';

/// Brand palette — mirrors `client/tailwind.config.js` and `client/src/index.css`
/// exactly, so the Flutter client renders with the same MINIDIZER identity
/// as the web client.
class AppColors {
  AppColors._();

  // Core brand colors
  static const navy = Color(0xFF4B5A3C); // olive / "navy" token in the web app
  static const navy50 = Color(0xFFF0F1EC);
  static const brandOrange = Color(0xFFFF8F3A); // "brand-blue" / "orange" token
  static const orangeDeep = Color(0xFFE97825);
  static const orangeHover = Color(0xFFF27F2A);
  static const oliveDeep = Color(0xFF35402A);
  static const beige = Color(0xFFE3D8C5);
  static const beigeBorder = Color(0xFFD4C7B0);
  static const ink = Color(0xFF1F241B);
  static const surface = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFE3D8C5);
  static const success = Color(0xFF4B5A3C);
  static const warning = Color(0xFFA66B1E);
  static const danger = Color(0xFFB45345);
  static const bgPaper = Color(0xFFFAF7F2);

  // Slate scale
  static const slate50 = Color(0xFFFBF9F5);
  static const slate100 = Color(0xFFF3EEE5);
  static const slate200 = Color(0xFFD4C7B0);
  static const slate300 = Color(0xFFC6B99F);
  static const slate350 = Color(0xFFB6AA94);
  static const slate400 = Color(0xFF8A8D7C);
  static const slate500 = Color(0xFF68705F);
  static const slate600 = Color(0xFF4E5647);
  static const slate700 = Color(0xFF353F2E);
  static const slate800 = Color(0xFF293222);
  static const slate900 = Color(0xFF1F241B);

  static Color withOpacityTone(Color color, double opacity) =>
      color.withOpacity(opacity);
}
