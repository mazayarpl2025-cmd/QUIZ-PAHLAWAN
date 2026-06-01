// lib/widgets/theme_toggle_button.dart
import 'package:flutter/material.dart';
import '../services/theme_store_service.dart';

class ThemeToggleButton extends StatelessWidget {
  final EdgeInsets padding;
  final double iconSize;
  final Color? activeColor;
  final Color? inactiveColor;

  const ThemeToggleButton({
    super.key,
    this.padding = const EdgeInsets.all(12),
    this.iconSize = 24,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ValueListenableBuilder(
      valueListenable: ThemeStoreService.currentTheme,
      builder: (context, appTheme, _) {
        final isDark = appTheme?.brightness == Brightness.dark;
        return Tooltip(
          message: isDark == true ? 'Mode Cerah' : 'Mode Gelap',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await ThemeStoreService.equipTheme(
                  isDark == true ? 'default_light' : 'default_dark',
                );
              },
              child: Padding(
                padding: padding,
                child: Icon(
                  isDark == true
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  size: iconSize,
                  color: activeColor ?? theme.iconTheme.color,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
