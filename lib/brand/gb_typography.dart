import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'gb_colors.dart';

class GBTypography {
  GBTypography._();

  static TextStyle get logo => GoogleFonts.outfit(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    letterSpacing: 5,
    color: GBColors.ivory,
  );

  static TextStyle get heritage => GoogleFonts.outfit(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    letterSpacing: 3,
    color: GBColors.grey,
  );

  static TextStyle get pageTitle => GoogleFonts.outfit(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    color: GBColors.ivory,
  );

  static TextStyle get sectionTitle => GoogleFonts.outfit(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: GBColors.ivory,
  );

  static TextStyle get cardTitle => GoogleFonts.outfit(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: GBColors.ivory,
  );

  static TextStyle get body => GoogleFonts.outfit(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: GBColors.ivory,
  );

  static TextStyle get caption => GoogleFonts.outfit(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: GBColors.grey,
  );

  static TextStyle get button => GoogleFonts.outfit(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: GBColors.ivory,
  );

  static TextStyle get value => GoogleFonts.outfit(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: GBColors.champagneGold,
  );
}
