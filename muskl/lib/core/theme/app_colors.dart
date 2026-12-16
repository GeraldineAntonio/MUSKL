import 'package:flutter/material.dart';

/// Paleta MUSKL en azul cobalto con superficies neutras azuladas.
class AppColors {
  AppColors._();

  static bool isLightMode = false;

  static Color get bg =>
      isLightMode ? const Color(0xFFF2F5FA) : const Color(0xFF101722);
  static Color get bgDeep =>
      isLightMode ? const Color(0xFFFFFFFF) : const Color(0xFF090F18);
  static Color get surface =>
      isLightMode ? const Color(0xFFFFFFFF) : const Color(0xFF161F2B);
  static Color get surfaceHigh =>
      isLightMode ? const Color(0xFFD8E1EE) : const Color(0xFF2F3C4E);
  static Color get surfaceRaised =>
      isLightMode ? const Color(0xFFF7F9FD) : const Color(0xFF1D2938);
  // Keep the existing name so all screens using the brand color update together.
  static const red = Color(0xFF0A4FA8);
  static const redLight = Color(0xFF5B96E8);
  static const danger = Color(0xFFE34B55);
  static Color get textAccent =>
      isLightMode ? const Color(0xFF174B86) : const Color(0xFF8BB8F4);
  static Color get accent =>
      isLightMode ? const Color(0xFF1F5A9F) : const Color(0xFFA6C9F6);
  static Color get white =>
      isLightMode ? const Color(0xFF191B21) : const Color(0xFFFFFFFF);
  static Color get textMuted =>
      isLightMode ? const Color(0xFF4E5968) : const Color(0xFFB8C4D4);
  static Color get success =>
      isLightMode ? const Color(0xFF16804D) : const Color(0xFF3DDC84);
  static const buttonForeground = Color(0xFFFFFFFF);
}
