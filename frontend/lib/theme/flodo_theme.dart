import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FlodoTheme {
  // ── Brand Colors ────────────────────────────
  static const primary = Color(0xFF001674);
  static const primaryContainer = Color(0xFF1A2E94);
  static const surface = Color(0xFFFCF9F8);
  static const surfaceContainer = Color(0xFFF0EDEC);
  static const surfaceContainerLow = Color(0xFFF6F3F2);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerHigh = Color(0xFFEBE7E7);
  static const onSurface = Color(0xFF1C1B1B);
  static const onSurfaceVariant = Color(0xFF45464E);
  static const outline = Color(0xFF75777E);
  static const outlineVariant = Color(0xFFC6C6CE);

  // ── Status Colors ────────────────────────────
  static const statusTodo = Color(0xFF75777E);
  static const statusTodoContainer = Color(0xFFE5E2E1);
  static const statusInProgress = Color(0xFF1565C0);
  static const statusInProgressContainer = Color(0xFFD0E4FF);
  static const statusDone = Color(0xFF1B6B30);
  static const statusDoneContainer = Color(0xFFB7F0C8);

  // ── Typography ──────────────────────────────
  static TextTheme get textTheme => TextTheme(
        displayLarge: GoogleFonts.manrope(
          fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: onSurface),
        headlineMedium: GoogleFonts.manrope(
          fontSize: 22, fontWeight: FontWeight.w700, color: onSurface),
        headlineSmall: GoogleFonts.manrope(
          fontSize: 18, fontWeight: FontWeight.w600, color: onSurface),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16, fontWeight: FontWeight.w600, color: onSurface),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16, fontWeight: FontWeight.w400, color: onSurface),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14, fontWeight: FontWeight.w400, color: onSurfaceVariant),
        bodySmall: GoogleFonts.inter(
          fontSize: 12, fontWeight: FontWeight.w400, color: onSurfaceVariant),
        labelSmall: GoogleFonts.inter(
          fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: onSurface),
      );

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.light(
          primary: primary,
          onPrimary: Colors.white,
          primaryContainer: primaryContainer,
          surface: surface,
          onSurface: onSurface,
          outlineVariant: outlineVariant,
          surfaceContainerLowest: surfaceContainerLowest,
          surfaceContainerLow: surfaceContainerLow,
          surfaceContainer: surfaceContainer,
        ),
        textTheme: textTheme,
        scaffoldBackgroundColor: surface,
        cardTheme: CardThemeData(
          color: surfaceContainerLowest,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surfaceContainerLow,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: GoogleFonts.inter(fontSize: 14, color: onSurfaceVariant),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: GoogleFonts.manrope(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: surface,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: GoogleFonts.manrope(
            fontSize: 20, fontWeight: FontWeight.w700, color: onSurface),
          iconTheme: const IconThemeData(color: onSurface),
        ),
        dividerColor: Colors.transparent,
      );
}
