import 'package:flutter/material.dart';


abstract final class AppColors {
  static const primary = Color(0xFF1C6090);
  static const deep = Color(0xFF004A75);
  static const ice = Color(0xFFE8F2FF);
  static const coral = Color(0xFFFF7A59);
  static const ink = Color(0xFF161C23);
  static const background = Color(0xFFF8F9FE);
  static const secondaryText = Color(0xFF41474F);
  static const outline = Color(0xFFC1C7D0);
  static const container = Color(0xFFEDEEF2);
  static const error = Color(0xFFBA1A1A);
}
abstract final class AppSpace {
  static const xs = 4.0, sm = 8.0, md = 16.0, lg = 24.0, xl = 32.0, section = 48.0;
}
ThemeData pharmacyTheme() {
  final base = ThemeData(useMaterial3: true, fontFamily: 'IBM Plex Sans Arabic', fontFamilyFallback: const ['Noto Sans Arabic', 'Arial'], colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(primary: AppColors.primary, onPrimary: Colors.white, surface: AppColors.background, onSurface: AppColors.ink, error: AppColors.error), scaffoldBackgroundColor: AppColors.background);
  final text = base.textTheme.apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
  return base.copyWith(appBarTheme:const AppBarTheme(backgroundColor:AppColors.background,foregroundColor:AppColors.ink,centerTitle:true,elevation:0,scrolledUnderElevation:0),outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(foregroundColor:AppColors.primary,minimumSize:const Size(0,44),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)),side:const BorderSide(color:AppColors.outline))),chipTheme:base.chipTheme.copyWith(backgroundColor:Colors.white,selectedColor:AppColors.ice,side:const BorderSide(color:AppColors.outline),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(24))),textTheme: text.copyWith(
    displaySmall: text.displaySmall?.copyWith(fontSize: 28, height: 36/28, fontWeight: FontWeight.w700),
    headlineLarge: text.headlineLarge?.copyWith(fontSize: 26, height: 34/26, fontWeight: FontWeight.w700),
    headlineMedium: text.headlineMedium?.copyWith(fontSize: 22, height: 30/22, fontWeight: FontWeight.w700),
    titleMedium: text.titleMedium?.copyWith(fontSize: 16, height: 1.5, fontWeight: FontWeight.w600),
    bodyMedium: text.bodyMedium?.copyWith(fontSize: 15, height: 1.6),
    labelLarge: text.labelLarge?.copyWith(fontSize: 15, height: 20/15, fontWeight: FontWeight.w600),
    labelSmall: text.labelSmall?.copyWith(fontSize: 12, height: 16/12, fontWeight: FontWeight.w500),
  ), filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white, minimumSize: const Size(0,52), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)))),
  inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.outline)), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.outline))));
}
