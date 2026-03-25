import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brutalist Terminal Palette
  static const Color background = Color(0xFF0A0C0A);
  static const Color surface = Color(0xFF0F120F);
  static const Color surfaceVariant = Color(0xFF141814);
  static const Color surfaceElevated = Color(0xFF1A1E1A);

  static const Color primary = Color(0xFF00FF41); // Matrix green
  static const Color primaryMuted = Color(0x4D00FF41);
  static const Color primaryContainer = Color(0xFF0A1F0A);

  static const Color amber = Color(0xFFFFB800); // Amber terminal
  static const Color amberMuted = Color(0x4DFFB800);

  static const Color success = Color(0xFF00FF41);
  static const Color successMuted = Color(0x3300FF41);
  static const Color warning = Color(0xFFFFB800);
  static const Color warningMuted = Color(0x33FFB800);
  static const Color error = Color(0xFFFF3333);
  static const Color errorMuted = Color(0x33FF3333);

  static const Color textPrimary = Color(0xFFE8FFE8);
  static const Color textSecondary = Color(0xFF7FBF7F);
  static const Color textMuted = Color(0xFF3A5C3A);

  static const Color gridLine = Color(0xFF1A2A1A);
  static const Color border = Color(0xFF2A3A2A);
  static const Color borderBright = Color(0xFF00FF41);

  // Legacy compat aliases
  static const Color glassSurface = Color(0x0D00FF41);
  static const Color glassBorder = Color(0x1A00FF41);
  static const Color glassHighlight = Color(0x0800FF41);

  static const Color researchColor = Color(0xFF00BFFF);
  static const Color judgementColor = Color(0xFFFFB800);
  static const Color lockedColor = Color(0xFF00FF41);
  static const Color activeColor = Color(0xFF00FF41);
  static const Color completedColor = Color(0xFF3A5C3A);

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: primary,
      primaryContainer: primaryContainer,
      secondary: amber,
      secondaryContainer: Color(0xFF1A1200),
      surface: surface,
      surfaceContainerHighest: surfaceVariant,
      error: error,
      onPrimary: Color(0xFF0A0C0A),
      onSecondary: Color(0xFF0A0C0A),
      onSurface: textPrimary,
      onError: Color(0xFF0A0C0A),
      outline: Color(0xFF2A3A2A),
      outlineVariant: Color(0xFF1A2A1A),
      inverseSurface: Color(0xFFE8FFE8),
      onInverseSurface: Color(0xFF0A0C0A),
      tertiary: amber,
      tertiaryContainer: Color(0xFF1A1200),
    ),
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.jetBrainsMonoTextTheme(
      const TextTheme(
        displayLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: 2.0,
        ),
        displayMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: 1.5,
        ),
        displaySmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: 1.0,
        ),
        headlineLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: 1.2,
        ),
        headlineMedium: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: 1.0,
        ),
        headlineSmall: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 0.8,
        ),
        titleLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 0.6,
        ),
        titleMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textPrimary,
          letterSpacing: 0.5,
        ),
        titleSmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textSecondary,
          letterSpacing: 0.4,
        ),
        bodyLarge: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: textPrimary,
          height: 1.6,
          letterSpacing: 0.2,
        ),
        bodyMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.5,
          letterSpacing: 0.1,
        ),
        bodySmall: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w400,
          color: textMuted,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: primary,
          letterSpacing: 1.5,
        ),
        labelMedium: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textSecondary,
          letterSpacing: 1.2,
        ),
        labelSmall: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textMuted,
          letterSpacing: 1.0,
        ),
      ),
    ),
    appBarTheme: const AppBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: primary,
        letterSpacing: 1.5,
      ),
      iconTheme: IconThemeData(color: textSecondary, size: 20),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      elevation: 0,
      indicatorColor: primaryMuted,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: 'JetBrains Mono',
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: primary,
            letterSpacing: 1.0,
          );
        }
        return const TextStyle(
          fontFamily: 'JetBrains Mono',
          fontSize: 9,
          fontWeight: FontWeight.w500,
          color: textMuted,
          letterSpacing: 1.0,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: primary, size: 20);
        }
        return const IconThemeData(color: textMuted, size: 20);
      }),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: const BorderSide(color: border, width: 1),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceVariant,
      selectedColor: primaryMuted,
      labelStyle: const TextStyle(
        fontFamily: 'JetBrains Mono',
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: textSecondary,
        letterSpacing: 0.8,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: const BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surfaceVariant,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: border),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.zero,
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
      labelStyle: const TextStyle(
        color: textMuted,
        fontFamily: 'JetBrains Mono',
        letterSpacing: 0.8,
      ),
      hintStyle: const TextStyle(
        color: textMuted,
        fontFamily: 'JetBrains Mono',
        letterSpacing: 0.5,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: gridLine,
      thickness: 1,
      space: 1,
    ),
    iconTheme: const IconThemeData(color: textSecondary, size: 18),
    extensions: const [WFColors()],
  );

  static ThemeData get lightTheme => darkTheme;
}

@immutable
class WFColors extends ThemeExtension<WFColors> {
  const WFColors();

  @override
  WFColors copyWith() => const WFColors();

  @override
  WFColors lerp(ThemeExtension<WFColors>? other, double t) => this;
}
