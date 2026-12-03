import 'package:flutter/material.dart';

/// Mesma paleta do frontend Vue (src/style.css).
abstract class Cores {
  static const primaria = Color(0xFF4F46E5);
  static const fundo = Color(0xFFF3F4F8);
  static const texto = Color(0xFF1F2430);
  static const textoSuave = Color(0xFF6B7280);
  static const borda = Color(0xFFE2E5EE);
  static const favorito = Color(0xFFF59E0B);
  static const erro = Color(0xFFB91C1C);
  static const sucesso = Color(0xFF15803D);
}

final tema = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: Cores.primaria,
    primary: Cores.primaria,
    error: Cores.erro,
    surface: Colors.white,
  ),
  scaffoldBackgroundColor: Cores.fundo,
  // Troca de telas com fade + leve deslize, igual em Android e web.
  pageTransitionsTheme: const PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    },
  ),
  textTheme: Typography.blackMountainView.apply(
    bodyColor: Cores.texto,
    displayColor: Cores.texto,
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: Cores.borda),
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  ),
);
