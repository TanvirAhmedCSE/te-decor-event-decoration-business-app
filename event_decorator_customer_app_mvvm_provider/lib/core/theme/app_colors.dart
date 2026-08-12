import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  //  Brand
  static const Color primary = Color(0xFF6B3F4E);
  static const Color primaryDark = Color(0xFF3D2530); // header / pressed states
  static const Color primaryLight = Color(
    0xFFEFE1E5,
  ); // selected / highlight bg
  static const Color accent = Color(0xFFC9A24B);

  //  Backgrounds
  static const Color background = Color(0xFFFAF7F3); // page background
  static const Color surface = Color(0xFFFFFFFF); // cards, sheets
  static const Color surfaceMuted = Color(0xFFF3EEEA); // input fill, chips

  //  Text
  static const Color textPrimary = Color(0xFF2B2530);
  static const Color textSecondary = Color(0xFF8C8290);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  //  Borders / dividers
  static const Color border = Color(0xFFE6DFE1);
  static const Color divider = Color(0xFFEDE7E9);

  //  Status
  static const Color success = Color(0xFF3F8F5F);
  static const Color error = Color(0xFFB3413B);
  static const Color warning = Color(0xFFC9822B);
}
