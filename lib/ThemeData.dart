// ThemeData.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/theme_model.dart';

class ThemeService {
  static final ValueNotifier<ThemeMode> themeMode =
      ValueNotifier<ThemeMode>(ThemeMode.light);

  static bool isDark() => themeMode.value == ThemeMode.dark;

  static void toggle() {
    themeMode.value = isDark() ? ThemeMode.light : ThemeMode.dark;
  }

  static void setDark(bool dark) {
    themeMode.value = dark ? ThemeMode.dark : ThemeMode.light;
  }

  static void init() {}
}

/// Builds a full Material [ThemeData] from a theme-store [AppTheme].
ThemeData buildThemeDataFromAppTheme(AppTheme appTheme) {
  final isDark = appTheme.brightness == Brightness.dark;
  final primary = appTheme.primaryColor;
  final onPrimary = isDark ? appTheme.backgroundColor : Colors.white;
  final surface = appTheme.backgroundColor;
  final onSurface = appTheme.textColor;
  final card = appTheme.cardColor;
  final outline = Color.alphaBlend(
    appTheme.subTextColor.withValues(alpha: 0.35),
    card,
  );

  final textTheme = GoogleFonts.poppinsTextTheme(
    TextTheme(
      headlineMedium: TextStyle(
        fontWeight: FontWeight.w700,
        color: appTheme.textColor,
      ),
      titleLarge: TextStyle(
        fontWeight: FontWeight.w600,
        color: appTheme.textColor,
      ),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w600,
        color: appTheme.textColor,
      ),
      bodyLarge: TextStyle(color: appTheme.textColor),
      bodyMedium: TextStyle(color: appTheme.textColor),
      bodySmall: TextStyle(color: appTheme.subTextColor),
      labelLarge: TextStyle(
        fontWeight: FontWeight.w600,
        color: appTheme.textColor,
      ),
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: appTheme.brightness,
    scaffoldBackgroundColor: surface,
    primaryColor: primary,
    cardColor: card,
    colorScheme: ColorScheme(
      brightness: appTheme.brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: appTheme.secondaryColor,
      onSecondary: onPrimary,
      surface: surface,
      onSurface: onSurface,
      error: Colors.red.shade700,
      onError: Colors.white,
      surfaceContainerHighest: card,
      outline: outline,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: appTheme.textColor,
      iconTheme: IconThemeData(color: appTheme.textColor, size: 22),
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: appTheme.textColor,
      ),
    ),
    textTheme: textTheme,
    iconTheme: IconThemeData(color: appTheme.textColor, size: 22),
    cardTheme: CardThemeData(
      color: card,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: outline, width: isDark ? 1 : 0.5),
      ),
      margin: const EdgeInsets.symmetric(vertical: 6),
      clipBehavior: Clip.antiAlias,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 2,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? card.withValues(alpha: 0.95) : surface,
      labelStyle: TextStyle(color: appTheme.subTextColor),
      hintStyle: TextStyle(
        color: appTheme.subTextColor.withValues(alpha: 0.8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: outline, width: isDark ? 1 : 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primary, width: 1.5),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: appTheme.textColor,
      ),
      contentTextStyle: GoogleFonts.poppins(
        fontSize: 14,
        color: appTheme.subTextColor,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: isDark ? card : appTheme.textColor,
      contentTextStyle: GoogleFonts.poppins(color: Colors.white),
    ),
    dividerTheme: DividerThemeData(
      color: outline.withValues(alpha: 0.6),
      thickness: 1,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return onPrimary;
        return appTheme.subTextColor;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return primary;
        return appTheme.subTextColor.withValues(alpha: 0.4);
      }),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: card,
      selectedItemColor: primary,
      unselectedItemColor: appTheme.subTextColor,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onPrimary,
    ),
  );
}

// ✅ IMPROVED Light theme colors - Much lighter for better contrast
const Color lightBackground = Color(0xFFF5F7FA);      // Much lighter background
const Color lightCard = Color(0xFFFFFFFF);             // Pure white cards
const Color lightCardBorder = Color(0xFFE0E8F0);      // Lighter borders
const Color lightPrimary = Color(0xFF2D5A7B);
const Color lightOnPrimary = Color(0xFFFFFFFF);
const Color lightSurfaceVariant = Color(0xFFF5F7FA);

// Dark theme colors
const Color darkBackground = Color(0xFF0F1216);
const Color darkCard = Color(0xFF1A1E24);
const Color darkCardStroke = Color(0xFF2A3540);
const Color darkPrimary = Color(0xFF6BA3D0);
const Color darkOnPrimary = Color(0xFF0F1216);
const Color darkSurfaceVariant = Color(0xFF23282E);

final TextTheme _lightTextTheme = GoogleFonts.poppinsTextTheme(
  const TextTheme(
    headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF1A1D21)),
    titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1D21)),
    titleMedium: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1D21)),
    bodyLarge: TextStyle(color: Color(0xFF1A1D21)),
    bodyMedium: TextStyle(color: Color(0xFF2D3238)),
    bodySmall: TextStyle(color: Color(0xFF5C636A)),
    labelLarge: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF1A1D21)),
  ),
);

final TextTheme _darkTextTheme = GoogleFonts.poppinsTextTheme(
  const TextTheme(
    headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
    titleLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
    titleMedium: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
    bodyLarge: TextStyle(color: Colors.white),
    bodyMedium: TextStyle(color: Color(0xFFD0D4D8)),
    bodySmall: TextStyle(color: Color(0xFF9CA3AB)),
    labelLarge: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
  ),
);

final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: lightBackground,
  primaryColor: lightPrimary,
  cardColor: lightCard,
  colorScheme: ColorScheme.light(
    primary: lightPrimary,
    onPrimary: lightOnPrimary,
    surface: lightBackground,
    onSurface: const Color(0xFF1A1D21),
    surfaceContainerHighest: lightCard,
    outline: lightCardBorder,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    foregroundColor: const Color(0xFF1A1D21),
    iconTheme: const IconThemeData(color: Color(0xFF1A1D21), size: 22),
    titleTextStyle: GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: const Color(0xFF1A1D21),
    ),
  ),
  textTheme: _lightTextTheme,
  iconTheme: const IconThemeData(color: Color(0xFF1A1D21), size: 22),
  cardTheme: CardThemeData(
    color: lightCard,
    elevation: 2,
    shadowColor: Colors.black.withOpacity(0.08),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: lightCardBorder, width: 0.5),
    ),
    margin: const EdgeInsets.symmetric(vertical: 6),
    clipBehavior: Clip.antiAlias,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: lightPrimary,
      foregroundColor: lightOnPrimary,
      elevation: 2,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: lightPrimary,
      textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFFF5F7FA),
    labelStyle: const TextStyle(color: Color(0xFF5C636A)),
    hintStyle: const TextStyle(color: Color(0xFF8A9199)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: lightCardBorder, width: 0.5),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: lightPrimary, width: 1.5),
    ),
  ),
  listTileTheme: ListTileThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  ),
  dialogTheme: DialogThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600),
    contentTextStyle: GoogleFonts.poppins(fontSize: 14),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    backgroundColor: const Color(0xFF2D3238),
    contentTextStyle: GoogleFonts.poppins(color: Colors.white),
  ),
  dividerTheme: DividerThemeData(color: lightCardBorder.withOpacity(0.6), thickness: 1),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? lightOnPrimary : const Color(0xFF8A9199)),
    trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? lightPrimary : const Color(0xFFD0D4D8)),
  ),
);

final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  scaffoldBackgroundColor: darkBackground,
  primaryColor: darkPrimary,
  cardColor: darkCard,
  colorScheme: ColorScheme.dark(
    primary: darkPrimary,
    onPrimary: darkOnPrimary,
    surface: darkBackground,
    onSurface: Colors.white,
    surfaceContainerHighest: darkCard,
    outline: darkCardStroke,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    foregroundColor: Colors.white,
    iconTheme: const IconThemeData(color: Colors.white, size: 22),
    titleTextStyle: GoogleFonts.poppins(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: Colors.white,
    ),
  ),
  textTheme: _darkTextTheme,
  iconTheme: const IconThemeData(color: Colors.white, size: 22),
  cardTheme: CardThemeData(
    color: darkCard,
    elevation: 2,
    shadowColor: Colors.black.withOpacity(0.3),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: darkCardStroke, width: 1),
    ),
    margin: const EdgeInsets.symmetric(vertical: 6),
    clipBehavior: Clip.antiAlias,
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: darkPrimary,
      foregroundColor: darkOnPrimary,
      elevation: 2,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: darkPrimary,
      textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: darkCard.withOpacity(0.95),
    labelStyle: const TextStyle(color: Color(0xFF9CA3AB)),
    hintStyle: const TextStyle(color: Color(0xFF6B7280)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: darkCardStroke, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: darkPrimary, width: 1.5),
    ),
  ),
  listTileTheme: ListTileThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  ),
  dialogTheme: DialogThemeData(
    backgroundColor: darkCard,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
    contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: const Color(0xFFD0D4D8)),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    backgroundColor: darkSurfaceVariant,
    contentTextStyle: GoogleFonts.poppins(color: Colors.white),
  ),
  dividerTheme: DividerThemeData(color: darkCardStroke.withOpacity(0.6), thickness: 1),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? darkOnPrimary : const Color(0xFF6B7280)),
    trackColor: WidgetStateProperty.resolveWith((states) =>
        states.contains(WidgetState.selected) ? darkPrimary : const Color(0xFF374151)),
  ),
);