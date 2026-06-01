import 'package:flutter/material.dart';

enum ThemeCategory { free, premium }

class AppTheme {
  final String id;
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color backgroundColor;
  final Color cardColor;
  final Color textColor;
  final Color subTextColor;
  final Brightness brightness;
  final int price;
  final ThemeCategory category;
  final bool isPurchased;
  final bool isEquipped;

  const AppTheme({
    required this.id,
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.backgroundColor,
    required this.cardColor,
    required this.textColor,
    required this.subTextColor,
    required this.brightness,
    required this.price,
    required this.category,
    this.isPurchased = false,
    this.isEquipped = false,
  });

  AppTheme copyWith({
    String? id,
    String? name,
    Color? primaryColor,
    Color? secondaryColor,
    Color? backgroundColor,
    Color? cardColor,
    Color? textColor,
    Color? subTextColor,
    Brightness? brightness,
    int? price,
    ThemeCategory? category,
    bool? isPurchased,
    bool? isEquipped,
  }) {
    return AppTheme(
      id:              id              ?? this.id,
      name:            name            ?? this.name,
      primaryColor:    primaryColor    ?? this.primaryColor,
      secondaryColor:  secondaryColor  ?? this.secondaryColor,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      cardColor:       cardColor       ?? this.cardColor,
      textColor:       textColor       ?? this.textColor,
      subTextColor:    subTextColor    ?? this.subTextColor,
      brightness:      brightness      ?? this.brightness,
      price:           price           ?? this.price,
      category:        category        ?? this.category,
      isPurchased:     isPurchased     ?? this.isPurchased,
      isEquipped:      isEquipped      ?? this.isEquipped,
    );
  }

  static List<AppTheme> get predefinedThemes => [
    const AppTheme(
      id:              'default_light',
      name:            'Default Light',
      primaryColor:    Color(0xFF2D5A7B),
      secondaryColor:  Color(0xFF6BA3D0),
      backgroundColor: Color(0xFFF5F7FA),
      cardColor:       Color(0xFFFFFFFF),
      textColor:       Color(0xFF1A1D21),
      subTextColor:    Color(0xFF5C636A),
      brightness:      Brightness.light,
      price:           0,
      category:        ThemeCategory.free,
    ),
    const AppTheme(
      id:              'default_dark',
      name:            'Default Dark',
      primaryColor:    Color(0xFF6BA3D0),
      secondaryColor:  Color(0xFF2D5A7B),
      backgroundColor: Color(0xFF0F1216),
      cardColor:       Color(0xFF1A1E24),
      textColor:       Colors.white,
      subTextColor:    Color(0xFF9CA3AB),
      brightness:      Brightness.dark,
      price:           0,
      category:        ThemeCategory.free,
    ),
  ];
}
