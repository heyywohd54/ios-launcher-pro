import 'package:flutter/material.dart';

class IOSColors {
  static const Color blue = Color(0xFF007AFF);
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF1C1C1E);
}

class IOSTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'SF Pro Display',
      scaffoldBackgroundColor: IOSColors.lightBackground,
      colorScheme: const ColorScheme.light(
        primary: IOSColors.blue,
        surface: IOSColors.white,
        onSurface: IOSColors.black,
      ),
    );
  }
}
