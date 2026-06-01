import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ThemeData.dart';
import '../models/theme_model.dart';
import '../score_service.dart';
import 'auth_service.dart'; // ← tambah import

class ThemeStoreService {
  static const String _purchasedThemesKey = 'purchased_themes';
  static const String _equippedThemeKey = 'equipped_theme';

  static final ValueNotifier<List<AppTheme>> themes =
      ValueNotifier<List<AppTheme>>([]);
  static final ValueNotifier<AppTheme?> currentTheme =
      ValueNotifier<AppTheme?>(null);

  // Initialize: load from SharedPreferences
  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();

    // Load purchased themes
    final purchasedIds = prefs.getStringList(_purchasedThemesKey) ?? [];

    // Load equipped theme
    final equippedId = prefs.getString(_equippedThemeKey) ?? 'default_light';

    // Admin gratis semua premium
    final isAdmin = AuthService.isAdmin;

    // Update themes with purchase status
    final updatedThemes = AppTheme.predefinedThemes.map((theme) {
      final isPurchased = purchasedIds.contains(theme.id) ||
          theme.price == 0 ||
          isAdmin; // ← admin dapat semua gratis
      final isEquipped = equippedId == theme.id;
      return theme.copyWith(
        isPurchased: isPurchased,
        isEquipped: isEquipped,
      );
    }).toList();

    themes.value = updatedThemes;

    // Set current equipped theme and apply app-wide
    final equipped = updatedThemes.firstWhere(
      (t) => t.id == equippedId,
      orElse: () => updatedThemes.first,
    );
    currentTheme.value = equipped;
    applyTheme(equipped.id);
  }

  // Purchase a theme
  static Future<bool> purchaseTheme(String themeId) async {
    final theme = themes.value.firstWhere((t) => t.id == themeId);

    // Check if already purchased
    if (theme.isPurchased) return true;

    // Admin gratis — skip coin check
    if (AuthService.isAdmin) {
      final newThemes = themes.value.map((t) {
        if (t.id == themeId) return t.copyWith(isPurchased: true);
        return t;
      }).toList();
      themes.value = newThemes;
      return true;
    }

    // Check if user has enough coins
    if (ScoreService.score.value < theme.price) {
      return false; // Not enough coins
    }

    // Deduct coins
    await ScoreService.addPointsAndSync(-theme.price);

    // Mark as purchased
    final prefs = await SharedPreferences.getInstance();
    final purchasedIds = prefs.getStringList(_purchasedThemesKey) ?? [];
    purchasedIds.add(themeId);
    await prefs.setStringList(_purchasedThemesKey, purchasedIds);

    // Update themes list
    final newThemes = themes.value.map((t) {
      if (t.id == themeId) return t.copyWith(isPurchased: true);
      return t;
    }).toList();
    themes.value = newThemes;

    return true;
  }

  // Equip a theme
  static Future<void> equipTheme(String themeId) async {
    final theme = themes.value.firstWhere((t) => t.id == themeId);

    if (!theme.isPurchased) return;

    // Update equipped status
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_equippedThemeKey, themeId);

    // Update all themes (remove equipped flag from others)
    final newThemes = themes.value.map((t) {
      return t.copyWith(isEquipped: t.id == themeId);
    }).toList();
    themes.value = newThemes;

    // Update current theme
    currentTheme.value = newThemes.firstWhere((t) => t.id == themeId);

    applyTheme(themeId);
  }

  /// Applies equipped theme colors across the whole app (via [currentTheme]).
  static void applyTheme(String themeId) {
    final theme = themes.value.firstWhere(
      (t) => t.id == themeId,
      orElse: () => themes.value.first,
    );
    currentTheme.value = theme;
    ThemeService.setDark(theme.brightness == Brightness.dark);
  }

  /// Active [ThemeData] for [GetMaterialApp] — rebuild when [currentTheme] changes.
  static ThemeData get activeThemeData {
    final theme = currentTheme.value ?? AppTheme.predefinedThemes.first;
    return buildThemeDataFromAppTheme(theme);
  }

  // Get theme by ID
  static AppTheme? getTheme(String themeId) {
    try {
      return themes.value.firstWhere((t) => t.id == themeId);
    } catch (e) {
      return null;
    }
  }

  // Get free themes
  static List<AppTheme> get freeThemes {
    return themes.value.where((t) => t.category == ThemeCategory.free).toList();
  }

  // Get premium themes
  static List<AppTheme> get premiumThemes {
    return themes.value
        .where((t) => t.category == ThemeCategory.premium)
        .toList();
  }

  // Get purchased themes
  static List<AppTheme> get purchasedThemes {
    return themes.value.where((t) => t.isPurchased).toList();
  }

  static Future<List<AppTheme>> getAvailableThemes() async {
    return themes.value;
  }
}
