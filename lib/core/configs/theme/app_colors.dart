import 'package:flutter/material.dart';

class AppColors {
  // Soft, Modern Pastel Palette
  static const Color primaryBackground = Color(
    0xFFF7F4FB,
  ); // Airy pastel lavender / lilac mist
  static const Color cardContainer = Color(
    0xFFFFFFFF,
  ); // Pure white card surface
  static const Color cardPastel = Color(
    0xFFF1EBF9,
  ); // Soft pastel lavender card
  static const Color cardLight = Color(0xFFFFFFFF); // White surface
  static const Color primaryButton = Color(
    0xFF8F75E0,
  ); // Pastel periwinkle / lavender purple
  static const Color secondaryAccent = Color(
    0xFFFED1BA,
  ); // Pastel apricot / peach
  static const Color secondaryLight = Color(
    0xFFFFF1EB,
  ); // Lightest pastel peach

  // Pastel accent tones
  static const Color pastelLilac = Color(0xFFE4DBF8); // Soft lilac
  static const Color pastelMint = Color(0xFFBFEADB); // Soft sage / mint
  static const Color pastelSky = Color(0xFFBAE6FD); // Soft sky blue
  static const Color pastelRose = Color(0xFFFFC8D2); // Soft blush rose
  static const Color pastelButter = Color(0xFFFFF0B8); // Soft buttercup

  // Typography colors with high-contrast pastel readability
  static const Color textDark = Color(
    0xFF2C223D,
  ); // Deep plum charcoal for clear readability
  static const Color textMuted = Color(0xFF766A8A); // Soft slate lavender
  static const Color textSubtle = Color(0xFFA598BA); // Gentle muted grey-purple
  static const Color textWhite = Color(0xFFFFFFFF);

  // Status colors in pastel tones
  static const Color success = Color(0xFF38A169); // Gentle emerald green
  static const Color successPastel = Color(0xFFD1F2DF); // Mint chip background
  static const Color danger = Color(0xFFE55353); // Soft coral red
  static const Color dangerPastel = Color(0xFFFFDFDF); // Rose chip background
  static const Color warning = Color(0xFFE69A3B); // Warm apricot
  static const Color warningPastel = Color(0xFFFEF0D6); // Peach chip background

  // Aliases for clean compatibility
  static const Color primary = primaryButton;
  static const Color background = primaryBackground;
}
