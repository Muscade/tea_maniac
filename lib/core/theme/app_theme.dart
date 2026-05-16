import 'package:flutter/material.dart';

class AppTheme {
  // Warm saddle-brown seed — generates amber/brown primary, cream surface
  static const Color _seed = Color(0xFF8B4513);

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.light,
        ),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      );
}
