import 'package:material_ui/material_ui.dart';

/// Brand colors, the same tokens as the website (src/app/globals.css,
/// "Nile Harvest Reserve" design system).
abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF012D1D); // deep forest green: main buttons, headings
  static const forest = Color(0xFF1A4331); // muted forest: hover, navigation
  static const secondary = Color(0xFF3E6752); // softer green: links, small accents
  static const accent = Color(0xFFFDAC6A); // warm amber: the most important call to action
  static const mint = Color(0xFFC6F0DA); // success, highlights
  static const cream = Color(0xFFF9FAF5); // page background
  static const surface = Color(0xFFF3F4EF); // subtle fills
  static const surfaceHigh = Color(0xFFE7E9E4); // hover and active fills
  static const white = Color(0xFFFFFFFF); // cards
  static const danger = Color(0xFF93000A); // expired food, irreversible actions

  // Supporting tones
  static const accentStrong = Color(0xFFFFB77E); // accent pressed
  static const accentSoft = Color(0xFFFFDCC3); // amber badges
  static const accentInk = Color(0xFF9C5B23); // amber text readable on light backgrounds
  static const mintInk = Color(0xFF0F5B38); // green text on mint badges
  static const line = Color(0xFFE2E6DE); // borders and dividers

  // Text
  static const ink = Color(0xFF1A1C19); // main text
  static const muted = Color(0xFF414844); // secondary text
  static const subtle = Color(0xFF5F6661); // hints, placeholders (5.6:1 on cream, readable as small text)

  // Hairline borders: forest green at low opacity.
  static const outlineSoft = Color(0x141A4331); // 8%: cards
  static const inputBorder = Color(0x1F1A4331); // 12%: text fields
}

/// Soft shadows tinted with the brand green (design system levels 1 to 3).
abstract final class AppShadows {
  static const card = [
    BoxShadow(color: Color(0x0A012D1D), offset: Offset(0, 4), blurRadius: 20, spreadRadius: -2),
    BoxShadow(color: Color(0x05012D1D), offset: Offset(0, 2), blurRadius: 6, spreadRadius: -1),
  ];
  static const lift = [
    BoxShadow(color: Color(0x14012D1D), offset: Offset(0, 12), blurRadius: 32, spreadRadius: -4),
    BoxShadow(color: Color(0x08012D1D), offset: Offset(0, 4), blurRadius: 12, spreadRadius: -2),
  ];
}

/// Corner radii (design system "rounded" scale).
abstract final class AppRadius {
  static const sm = 8.0;
  static const md = 16.0; // text fields, small cards
  static const card = 20.0; // listing cards
  static const lg = 24.0; // sheets and dialogs
}
