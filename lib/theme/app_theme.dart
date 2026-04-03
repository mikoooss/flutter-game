import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgDark   = Color(0xFF1a1a2e);
  static const Color bgMid    = Color(0xFF16213e);
  static const Color bgLight  = Color(0xFF0f3460);
  static const Color accent1  = Color(0xFF4a90d9);
  static const Color accent2  = Color(0xFFe24b4a);
  static const Color gold     = Color(0xFFf5a623);
  static const Color purple   = Color(0xFF9b59b6);
  static const Color white    = Color(0xFFe8e8e8);
  static const Color grey     = Color(0xFF8a8a9a);
  static const Color hpGreen  = Color(0xFF2ecc71);
  static const Color hpYellow = Color(0xFFf39c12);
  static const Color hpRed    = Color(0xFFe74c3c);

  static ThemeData get theme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bgDark,
    fontFamily: 'Courier',
    colorScheme: const ColorScheme.dark(
      primary: accent1,
      secondary: accent2,
      surface: bgMid,
    ),
  );
}