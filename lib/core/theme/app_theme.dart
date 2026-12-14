import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Builds the app's Material 3 theme from the brand tokens (light only for now).
///
/// English uses Outfit for headings and Lexend for body text.
/// Arabic uses Cairo for everything, with taller lines for the diacritics.
abstract final class AppTheme {
  static const _outfit = 'Outfit';
  static const _lexend = 'Lexend';
  static const _cairo = 'Cairo';

  static ThemeData light({bool arabic = false}) {
    final textTheme = _textTheme(arabic: arabic);

    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.primary,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.mint,
      onPrimaryContainer: AppColors.primary,
      secondary: AppColors.forest,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.mint,
      onSecondaryContainer: AppColors.mintInk,
      tertiary: AppColors.accent,
      onTertiary: AppColors.primary,
      tertiaryContainer: AppColors.accentSoft,
      onTertiaryContainer: AppColors.accentInk,
      error: AppColors.danger,
      onError: AppColors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: AppColors.danger,
      surface: AppColors.cream,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.muted,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.surface,
      surfaceContainer: Color(0xFFEDEEE9),
      surfaceContainerHigh: AppColors.surfaceHigh,
      surfaceContainerHighest: Color(0xFFE2E3DE),
      outline: AppColors.subtle,
      outlineVariant: AppColors.line,
      shadow: AppColors.primary,
      // No colored tint on raised surfaces: the design uses soft shadows instead.
      surfaceTint: Color(0x00000000),
      inverseSurface: Color(0xFF2E312E),
      onInverseSurface: Color(0xFFF0F1EC),
      inversePrimary: Color(0xFFA5D0B8),
    );

    const pill = StadiumBorder();
    final buttonText = textTheme.labelLarge!.copyWith(fontWeight: FontWeight.w600);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 28);
    const buttonMinSize = Size(64, 48); // 48px: comfortable touch target

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.cream,
      fontFamily: arabic ? _cairo : _lexend,
      fontFamilyFallback: const [_cairo],
      textTheme: textTheme,

      // Smooth page changes: Android's newer "fade forwards" (works with predictive back),
      // the native slide on iOS.
      pageTransitionsTheme: PageTransitionsTheme(
        builders: {
          ...const PageTransitionsTheme().builders,
          TargetPlatform.android: const FadeForwardsPageTransitionsBuilder(),
        },
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: const Color(0x00000000),
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge!.copyWith(color: AppColors.primary),
      ),

      // Cards: white, rounded 20, hairline border (shadows come from AppCard).
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: const BorderSide(color: AppColors.outlineSoft),
        ),
      ),

      // Messages float above the bottom bar, rounded like the cards.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primary,
        contentTextStyle: textTheme.bodyMedium!.copyWith(color: AppColors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),

      // Buttons: all pill shaped.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: pill,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          shape: pill,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          minimumSize: buttonMinSize,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: pill,
          textStyle: buttonText,
        ),
      ),

      // Text fields: white, rounded 16, 52px tall, dark green border on focus.
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        hintStyle: textTheme.bodyLarge!.copyWith(color: AppColors.subtle),
        prefixIconColor: AppColors.muted,
        border: _inputBorder(AppColors.inputBorder),
        enabledBorder: _inputBorder(AppColors.inputBorder),
        focusedBorder: _inputBorder(AppColors.primary, width: 1.5),
        errorBorder: _inputBorder(AppColors.danger),
        focusedErrorBorder: _inputBorder(AppColors.danger, width: 1.5),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.primary,
        side: const BorderSide(color: AppColors.line),
        shape: pill,
        labelStyle: textTheme.labelMedium!.copyWith(color: AppColors.forest),
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),

      // Used by the EN / عربي switch: selected = dark green pill with white text.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          shape: const WidgetStatePropertyAll(pill),
          side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? AppColors.primary : AppColors.white,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? AppColors.white : AppColors.forest,
          ),
        ),
      ),

      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1, space: 1),

      // Bottom navigation: five tabs, so the labels are a little smaller and stay on one line.
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.mint,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall!.copyWith(
            fontSize: 11,
            letterSpacing: 0,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted,
          ),
        ),
      ),
    );
  }

  /// Text styles from the design system typography (mobile sizes).
  static TextTheme _textTheme({required bool arabic}) {
    final heading = arabic ? _cairo : _outfit;
    final body = arabic ? _cairo : _lexend;

    TextStyle style(
      String family,
      double size,
      FontWeight weight,
      double lineHeight, {
      double letterSpacing = 0,
      bool isHeading = false,
    }) {
      return TextStyle(
        fontFamily: family,
        fontFamilyFallback: const [_cairo],
        fontSize: size,
        fontWeight: weight,
        // Arabic needs more vertical room for the diacritics (website: 1.35 headings, 1.7 body).
        height: arabic ? (isHeading ? 1.35 : 1.7) : lineHeight / size,
        letterSpacing: arabic ? 0 : letterSpacing,
        color: AppColors.ink,
      );
    }

    return TextTheme(
      displayLarge: style(heading, 48, FontWeight.w600, 56, letterSpacing: -0.96, isHeading: true),
      displayMedium: style(heading, 36, FontWeight.w600, 44, letterSpacing: -0.54, isHeading: true),
      displaySmall: style(heading, 32, FontWeight.w600, 40, letterSpacing: -0.32, isHeading: true),
      headlineLarge: style(heading, 32, FontWeight.w600, 40, letterSpacing: -0.32, isHeading: true),
      headlineMedium: style(heading, 26, FontWeight.w600, 34, letterSpacing: -0.26, isHeading: true),
      headlineSmall: style(heading, 22, FontWeight.w500, 28, isHeading: true),
      titleLarge: style(heading, 18, FontWeight.w600, 24, isHeading: true),
      titleMedium: style(body, 16, FontWeight.w500, 22),
      titleSmall: style(body, 14, FontWeight.w500, 20),
      bodyLarge: style(body, 16, FontWeight.w400, 26),
      bodyMedium: style(body, 14, FontWeight.w400, 22),
      bodySmall: style(body, 12, FontWeight.w400, 18),
      labelLarge: style(body, 14, FontWeight.w500, 20),
      labelMedium: style(body, 12, FontWeight.w500, 16, letterSpacing: 0.24),
      labelSmall: style(body, 10, FontWeight.w600, 14, letterSpacing: 0.4),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

/// Extra button styles that the theme can't express as a default.
abstract final class AppButtonStyles {
  /// Warm amber pill for the most important call to action (e.g. "Join the movement").
  static final accent = FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.primary);
}
