// lib/pages/theme_shop_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_application_1/score_service.dart';
import '../models/theme_model.dart';
import '../services/theme_store_service.dart';
import '../widgets/theme_preview_card.dart';

class ThemeShopPage extends StatefulWidget {
  const ThemeShopPage({super.key});

  @override
  State<ThemeShopPage> createState() => _ThemeShopPageState();
}

class _ThemeShopPageState extends State<ThemeShopPage> {
  String _selectedTab = 'free'; // free, premium, owned

  @override
  void initState() {
    super.initState();
    ThemeStoreService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Toko Tema'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textColor,
        actions: [
          // User coins display
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: ValueListenableBuilder<int>(
              valueListenable: ScoreService.score,
              builder: (context, coins, _) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        '$coins',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Tab selector
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  _buildTab('GRATIS', 'free'),
                  _buildTab('PREMIUM', 'premium'),
                  _buildTab('TEMAKU', 'owned'),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Theme list
            Expanded(
              child: ValueListenableBuilder<List<AppTheme>>(
                valueListenable: ThemeStoreService.themes,
                builder: (context, themes, _) {
                  List<AppTheme> displayThemes;
                  switch (_selectedTab) {
                    case 'free':
                      displayThemes = themes.where((t) => t.category == ThemeCategory.free).toList();
                      break;
                    case 'premium':
                      displayThemes = themes.where((t) => t.category == ThemeCategory.premium && !t.isPurchased).toList();
                      break;
                    case 'owned':
                      displayThemes = themes.where((t) => t.isPurchased).toList();
                      break;
                    default:
                      displayThemes = [];
                  }

                  if (displayThemes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 64,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _selectedTab == 'premium'
                                ? 'Belum ada tema premium'
                                : 'Tidak ada tema',
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (_selectedTab == 'premium')
                            const SizedBox(height: 8),
                          if (_selectedTab == 'premium')
                            Text(
                              'Selesaikan quiz untuk mengumpulkan koin!',
                              style: theme.textTheme.bodySmall,
                            ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: displayThemes.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return ThemePreviewCard(
                        theme: displayThemes[index],
                        onThemeChanged: () {
                          setState(() {});
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(String label, String value) {
    final isSelected = _selectedTab == value;
    final theme = Theme.of(context);
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = value;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : theme.textTheme.bodyLarge?.color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}